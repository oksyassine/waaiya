import java.util.Properties

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("com.chaquo.python")
}

val ortVersion = "1.20.0"  // 1.20.0+: libonnxruntime.so aligned for 16 KB pages (Google Play, Android 15+ phones)
// yt-dlp bundled in the APK. The app updates itself from PyPI at run time (src/main/python/im_update.py);
// this is the floor it starts from.
val ytDlpVersion = "2026.10.26"
val ytDlpEjsVersion = "0.8.0"
val ort: Configuration by configurations.creating
val releaseAbis = listOf("arm64-v8a", "armeabi-v7a")
val abiSplit = providers.gradleProperty("imAbiSplit").map { it != "false" }.getOrElse(false)

// Release signing: a keystore.properties (storeFile, storePassword, keyAlias, keyPassword) outside the repo,
// by default ~/.config/islamic-mute-signing/keystore.properties, or -PimSigning=/path/keystore.properties.
// Without it, assembleRelease writes app-release-unsigned.apk. Keep the key safe: updates need the same key.
val signingProps = Properties().apply {
    val f = file(providers.gradleProperty("imSigning").getOrElse(
        System.getProperty("user.home") + "/.config/islamic-mute-signing/keystore.properties"))
    if (f.isFile) f.inputStream().use { load(it) }
}

// Screen blur: declare the accessibility service only on request (Play Protect blocks sideloaded apps that have one).
val blurA11y = providers.gradleProperty("imBlurA11y").isPresent

// Store builds (docs/DISTRIBUTION.md). -PimPlay: no yt-dlp self-update (Google Play forbids apps that download
// code to run). -PimNoLinks: no "Open a link" at all (its share target is disabled and the Links page is hidden).
val playBuild = providers.gradleProperty("imPlay").isPresent
val noLinks = providers.gradleProperty("imNoLinks").isPresent

// Waaiya moved from org.islamicmute.app to org.waaiya.app in 0.2.15 (docs/MOVE.md). -PimMoveBuild makes the last
// release under the old name: the same app, which offers to install the new one and hands its settings over to it.
val NEW_ID = "org.waaiya.app"
val OLD_ID = "org.islamicmute.app"
val moveBuild = providers.gradleProperty("imMoveBuild").isPresent

android {
    namespace = "org.waaiya.app"
    compileSdk = 36
    ndkVersion = "27.1.12297006"

    defaultConfig {
        applicationId = if (moveBuild) OLD_ID else NEW_ID
        minSdk = 29          // AudioPlaybackCapture
        targetSdk = 36       // Google Play: new apps and updates target Android 16 from 2026-08-31
        versionCode = 35
        versionName = "0.2.22"
        // Tests of the in-app update only (AppUpdate.kt): -PimTestVersionCode=N builds a "newer" app. Never for releases.
        providers.gradleProperty("imTestVersionCode").orNull?.let { versionCode = it.toInt(); versionNameSuffix = "-t$it" }
        buildConfigField("String", "YTDLP_VERSION", "\"$ytDlpVersion\"")
        buildConfigField("boolean", "BLUR_A11Y", blurA11y.toString())
        buildConfigField("boolean", "SELF_UPDATE", (!playBuild).toString())
        buildConfigField("boolean", "LINKS", (!noLinks).toString())
        buildConfigField("boolean", "MOVE_BUILD", moveBuild.toString())
        buildConfigField("String", "NEW_ID", "\"$NEW_ID\"")
        buildConfigField("String", "OLD_ID", "\"$OLD_ID\"")
        manifestPlaceholders["oldId"] = OLD_ID
        manifestPlaceholders["linksEnabled"] = (!noLinks).toString()
        if (blurA11y) versionNameSuffix = "-a11y"
        externalNativeBuild { cmake { arguments += listOf("-DORT_DIR=${layout.buildDirectory.get().asFile}/ort",
            "-DANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES=ON") } }  // 16 KB-aligned .so files (Google Play requires them)
        // Phones: 64- and 32-bit ARM (armeabi-v7a limits Chaquopy to Python <= 3.11). Chaquopy reads the ABIs here,
        // not per build type, so emulator builds add x86_64 with -PimX86.
        ndk { abiFilters += releaseAbis + (if (providers.gradleProperty("imX86").isPresent) listOf("x86_64") else emptyList()) }
    }
    if (!signingProps.isEmpty) signingConfigs.create("release") {
        storeFile = file(signingProps.getProperty("storeFile"))
        storePassword = signingProps.getProperty("storePassword")
        keyAlias = signingProps.getProperty("keyAlias")
        keyPassword = signingProps.getProperty("keyPassword")
    }
    buildTypes {
        debug {}
        release {
            // Phones only (32- and 64-bit ARM). Also limits the universal APK when -PimAbiSplit is set.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
            signingConfig = signingConfigs.findByName("release")  // null (unsigned APK) without keystore.properties
        }
    }
    // `./gradlew assembleRelease -PimAbiSplit`: one APK per ABI plus the universal one (about 10 MB instead of
    // 16 MB per download). Meant for release builds. Per-ABI versionCodes are not set here; add them before
    // publishing split APKs to a store that needs distinct codes (F-Droid, Play with multiple APKs).
    splits {
        abi {
            isEnable = abiSplit
            reset()
            include(*releaseAbis.toTypedArray())
            isUniversalApk = true
        }
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
    externalNativeBuild { cmake { path = file("src/main/cpp/CMakeLists.txt"); version = "3.22.1" } }
    packaging {
        jniLibs {
            useLegacyPackaging = true
            // ONNX Runtime's Java binding: unused (the engine calls the C API in libonnxruntime.so directly).
            excludes += "**/libonnxruntime4j_jni.so"
        }
    }
    buildFeatures {
        aidl = true         // ISetupService: the Shizuku UserService interface
        buildConfig = true  // APPLICATION_ID / VERSION_CODE for the UserService
    }
}

dependencies {
    implementation("com.microsoft.onnxruntime:onnxruntime-android:$ortVersion")  // ships libonnxruntime.so (C API)
    ort("com.microsoft.onnxruntime:onnxruntime-android:$ortVersion@aar")
    implementation("androidx.media3:media3-exoplayer:1.5.1")
    implementation("androidx.media3:media3-ui:1.5.1")
    implementation("androidx.media3:media3-transformer:1.5.1")  // "Save without music": filter audio, copy video
    // Shizuku: one-tap setup (DUMP + PROJECT_MEDIA) without a computer. See ShizukuSetup.kt.
    val shizukuVersion = "13.1.5"
    implementation("dev.rikka.shizuku:api:$shizukuVersion")
    implementation("dev.rikka.shizuku:provider:$shizukuVersion")
    // Wireless debugging setup on Android 11: the pairing password needs the TLS exporter, public in the SDK only from
    // Android 12 (android.net.ssl.SSLSockets). On Android 11 the adb TLS sockets come from this bundled Conscrypt,
    // whose Conscrypt.exportKeyingMaterial is public API. (No hidden-API calls anywhere: Google Play refuses them.)
    implementation("org.conscrypt:conscrypt-android:2.9.0")
    // Shared Flutter screens: ../ui_module (add-to-app, from source; included in settings.gradle.kts).
    implementation(project(":flutter"))
    // JVM tests of the parts with no Android classes (LoadMonitor, AudioDump): ./gradlew testDebugUnitTest
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.json:json:20240303")  // AppUpdateTest: Android's org.json is a stub in JVM tests
    // Host-side check of the Wireless debugging client against a real adbd (AdbInteropTest, skipped unless asked):
    // Conscrypt gives the JVM the TLS exporter that Android has built in. Tests only, not in the APK.
    testImplementation("org.conscrypt:conscrypt-openjdk-uber:2.5.2")
}

// The engine links ONNX Runtime's C API: unpack headers and .so files from the AAR for CMake.
val extractOrt by tasks.registering(Copy::class) {
    from({ zipTree(ort.singleFile) }) {
        include("headers/**", "jni/**")
    }
    into(layout.buildDirectory.dir("ort"))
}
tasks.matching { it.name.startsWith("configureCMake") || it.name.startsWith("buildCMake") }.configureEach {
    dependsOn(extractOrt)
}

// Bundle the voice model: -PimModel=/path/model.onnx (default: the int8 DeepFilterNet3 streaming export).
// A release build fails if any model in requiredModels is missing; a debug build warns and leaves that part out.
val modelAssets = layout.buildDirectory.dir("modelAssets")
val modelVoice = providers.gradleProperty("imModel").getOrElse(rootProject.file("../models/dfn3/dfn3_stream_int8.onnx").path)
val modelVision = rootProject.file("../models/vision")
fun modelFile(prop: String, default: File): File = file(providers.gradleProperty(prop).getOrElse(default.path))
val modelSinging = modelFile("imSingingModel", rootProject.file("../models/voice/v3/voice_v1_fp16.onnx"))
// asset name in the APK -> source file
val requiredModels = linkedMapOf(
    "voice.onnx" to file(modelVoice),
    "voice.state_init.bin" to file(modelVoice.removeSuffix(".onnx") + ".state_init.bin"),
    // Screen blur (models/vision/export_vision.py): person detector, woman/man classifier, nudity classifier.
    // -PimBlurPerson / -PimBlurGender / -PimBlurNsfw override; in a debug build a missing file just leaves that part out
    // (no gender model = every person covered; no nudity model = the nudity option reports "not available").
    "blur_person.onnx" to modelFile("imBlurPerson", modelVision.resolve("person_yolox_nano.onnx")),
    "blur_gender.onnx" to modelFile("imBlurGender", modelVision.resolve("gender_v4.onnx")),
    "blur_nsfw.onnx" to modelFile("imBlurNsfw", modelVision.resolve("nsfw_marqo_int8.onnx")),
    // Person segmenter (-PimBlurSeg): covers follow each person's outline; without it, whole rectangles.
    "blur_seg.onnx" to modelFile("imBlurSeg", modelVision.resolve("seg.onnx")),
    // "Keep singing" (setting keep_singing, a test): voice_v1, removes instruments and keeps singing voices
    // (eval/results/voice_v1_engine.md). -PimSingingModel overrides; models-v1 release (scripts/fetch_deps.sh models).
    "voice_singing.onnx" to modelSinging,
    "voice_singing.state_init.bin" to file(modelSinging.path.removeSuffix(".onnx") + ".state_init.bin"),
)
// Women's-singing detector: -PimDetector=/path/detector.onnx (default: models/detector/detector_v1.onnx if present).
// In the models-v1 release since 0.2.12 (scripts/fetch_deps.sh detector); a local build without it warns (CI fails).
val detectorModel = modelFile("imDetector", rootProject.file("../models/detector/detector_v1.onnx"))
// "Check for music" (docs/MUSIC_CHECK.md): the AudioSet tagger, -PimMusicTagger=/path or models/music/tagger_mn04.onnx
// (models-v1 release, scripts/fetch_deps.sh models; made by models/music/export_tagger.py). Without it the check
// says this version cannot check for music.
val musicTagger = modelFile("imMusicTagger", rootProject.file("../models/music/tagger_mn04.onnx"))
// Live captions (docs/CAPTIONS.md): the Arabic speech model, -PimCaptionsModel=/path, else
// models/asr/fastconformer_ar_int8.onnx (models/asr/export_fastconformer.py, 176 MB), else
// models/asr/omnilingual_300m_ctc_int8.onnx (models/asr/convert_omnilingual.py, ~365 MB, slower). Without one the
// captions card says this version has no Arabic speech model, and the player has no captions switch.
val captionsModel = modelFile("imCaptionsModel",
    listOf("fastconformer_ar_int8.onnx", "omnilingual_300m_ctc_int8.onnx")
        .map { rootProject.file("../models/asr/$it") }.firstOrNull { it.isFile }
        ?: rootProject.file("../models/asr/fastconformer_ar_int8.onnx"))
// TVs: the same voice model exported to run 4 hops (40 ms) per call (models/dfn3/export_multihop.py,
// then models/shrink.py --int8). A TV's 32-bit chip pays ~15 ms of fixed cost per call: one call per 10 ms hop
// cannot keep up there. -PimTvModel=/path or models/dfn3/dfn3_stream_k4_int8.onnx; without it TVs use voice.onnx.
val tvModel = modelFile("imTvModel", rootProject.file("../models/dfn3/dfn3_stream_k4_int8.onnx"))
val tvModelState = file(tvModel.path.removeSuffix(".onnx") + ".state_init.bin")
// Sync, not Copy: build/modelAssets ends up holding exactly the files found now, so a model whose source is gone
// cannot ship from a stale copy left there by an older build.
val copyModel by tasks.registering(Sync::class) {
    requiredModels.forEach { (asset, src) -> from(src) { rename { asset } } }
    from(detectorModel) { rename { "detector.onnx" } }
    from(musicTagger) { rename { "music_tagger.onnx" } }
    from(captionsModel) { rename { "captions_ar.onnx" } }
    if (tvModel.isFile && tvModelState.isFile) {
        from(tvModel) { rename { "voice_tv.onnx" } }
        from(tvModelState) { rename { "voice_tv.state_init.bin" } }
    }
    into(modelAssets)
}
// The check runs once the task graph is known, not as an action of copyModel: Gradle skips a copy task's actions
// when it is UP-TO-DATE, or NO-SOURCE when every model is missing, so a doFirst there could be bypassed.
// Same release test as copyLicences below: any task with "Release" in its name.
gradle.taskGraph.whenReady {
    if (!hasTask("${project.path}:copyModel")) return@whenReady
    val release = allTasks.any { it.name.contains("Release") }
    val missing = requiredModels.filterValues { !it.isFile }
    if (missing.isNotEmpty()) {
        val msg = "models missing: " + missing.entries.joinToString { (asset, src) -> "$asset (from $src)" } +
            ". Run scripts/fetch_deps.sh, or pass -PimModel / -PimBlurPerson / -PimBlurGender / -PimBlurNsfw / -PimBlurSeg / " +
            "-PimSingingModel."
        if (release) throw GradleException("Release build: $msg")
        logger.warn("warning: $msg Debug build continues without them.")
    }
    if (!detectorModel.isFile) {
        logger.warn("warning: no women's-singing detector at $detectorModel (-PimDetector=...): this " +
            (if (release) "release" else "debug") + " build has no women's-singing filter.")
    }
    if (!tvModel.isFile || !tvModelState.isFile) {
        logger.warn("warning: no TV model at $tvModel (-PimTvModel=..., with its .state_init.bin): TVs run voice.onnx, " +
            "too slow for most of them.")
    }
    if (!captionsModel.isFile) {
        logger.warn("warning: no Arabic speech model at $captionsModel (-PimCaptionsModel=...): this build has no live captions.")
    }
}
android.sourceSets["main"].assets.srcDir(modelAssets)

// -PimBlurA11y: also declare the screen blur's accessibility service (touches pass through the covers).
androidComponents {
    onVariants { v ->
        if (blurA11y) v.sources.manifests.addStaticManifestFile("src/blurA11y/AndroidManifest.xml")
        // Worship: reply to calls by SMS during prayer (WorshipSms). Not in Play builds (-PimPlay): Google Play
        // restricts SMS and call-log permissions.
        if (!providers.gradleProperty("imPlay").isPresent) v.sources.manifests.addStaticManifestFile("src/smsReply/AndroidManifest.xml")
        // App updates (AppUpdate.kt): not in Play builds, where Google Play updates the app.
        if (!providers.gradleProperty("imPlay").isPresent) v.sources.manifests.addStaticManifestFile("src/selfUpdate/AndroidManifest.xml")
        // The old app's last version (org.islamicmute.app): its launcher entry under the old name, and MoveProvider
        if (moveBuild) v.sources.manifests.addStaticManifestFile("src/move/AndroidManifest.xml")
        // -PimNoLinks: the link screens and the export service are left out of the manifest, not only hidden.
        if (noLinks) v.sources.manifests.addStaticManifestFile("src/noLinks/AndroidManifest.xml")
    }
}

// Link feature: yt-dlp (+ EJS scripts) under Python 3.11, and QuickJS shipped as an executable named lib*.so so it
// is extracted to nativeLibraryDir, the only place an app may execute files from.
chaquopy {
    defaultConfig {
        version = "3.11"
        providers.gradleProperty("imBuildPython").orNull?.let { buildPython(it) }
        // -PimNoLinks: no yt-dlp in the package at all (store builds: a bundled downloader is a rejection risk even
        // when nothing can reach it). Python itself stays: Links.kt compiles against it.
        if (!noLinks) pip {
            install("yt-dlp==$ytDlpVersion")
            install("yt-dlp-ejs==$ytDlpEjsVersion")
        }
    }
    if (noLinks) sourceSets { getByName("main") { setSrcDirs(listOf("src/noLinks/python")) } }
}
val qjsLibs = layout.buildDirectory.dir("qjsLibs")
val buildQjs by tasks.registering(Exec::class) {
    val abis = android.defaultConfig.ndk.abiFilters.toList().sorted()
    inputs.file("../tools/build_qjs.sh")
    inputs.property("abis", abis)
    outputs.dir(qjsLibs)
    executable = "bash"
    args(listOf(file("../tools/build_qjs.sh").path, android.sdkDirectory.path, android.ndkDirectory.path,
        layout.buildDirectory.dir("qjs").get().asFile.path, qjsLibs.get().asFile.path) + abis)
}
if (!noLinks) {  // QuickJS runs yt-dlp's YouTube scripts: links only
    android.sourceSets["main"].jniLibs.srcDir(qjsLibs)
    tasks.named("preBuild") { dependsOn(buildQjs) }
}
android.packaging.jniLibs.useLegacyPackaging = true
android.androidResources.noCompress += listOf("onnx", "bin")
tasks.named("preBuild") { dependsOn(copyModel) }

// Open-source licences screen (LicencesActivity): the texts are copied from the repository at build time so the
// app always shows the current NOTICE / THIRD_PARTY_LICENSES.md. android/app/licences/ holds the licence texts
// that exist nowhere else in the repository (Shizuku-API, DeepFilterNet).
// ONNX Runtime's LICENSE and ThirdPartyNotices.txt are not in the AAR: they are taken from the ONNX Runtime
// same version's files in third_party/onnxruntime-android/ (scripts/fetch_deps.sh ort-android, or -PimOrtDir=...).
// A release build fails without them; a debug build gets a placeholder pointing to the upstream file.
val licenceAssets = layout.buildDirectory.dir("licenceAssets")
val copyLicences by tasks.registering(Sync::class) {
    val repo = rootProject.file("..")
    val ortDir = file(providers.gradleProperty("imOrtDir").getOrElse(repo.resolve("third_party/onnxruntime-android").path))
    val rootTexts = mapOf(
        "NOTICE" to "NOTICE.txt",
        "LICENSE" to "LICENSE-AGPL-3.0.txt",
        "THIRD_PARTY_LICENSES.md" to "THIRD_PARTY_LICENSES.txt",  // .txt: WebView shows it as plain text
        "models/detector/efficientat/LICENSE" to "EfficientAT-LICENSE.txt",
    )
    val ortVersionFile = ortDir.resolve("VERSION_NUMBER")
    val ortOk = ortVersionFile.isFile && ortVersionFile.readText().trim() == ortVersion &&
        ortDir.resolve("LICENSE").isFile && ortDir.resolve("ThirdPartyNotices.txt").isFile
    rootTexts.forEach { (src, dst) -> from(repo.resolve(src)) { rename { dst } } }
    from("licences")
    if (ortOk) from(ortDir) { include("LICENSE", "ThirdPartyNotices.txt"); rename { "onnxruntime-${it.removeSuffix(".txt")}.txt" } }
    into(licenceAssets.map { it.dir("licences") })
    outputs.upToDateWhen { false }  // cheap, and the release/debug check below must run every time
    doFirst {
        val missing = rootTexts.keys.filterNot { repo.resolve(it).isFile }
        if (missing.isNotEmpty()) throw GradleException("Licence texts missing: $missing")
        if (!ortOk) {
            val msg = "ONNX Runtime $ortVersion LICENSE / ThirdPartyNotices.txt not found in $ortDir " +
                "(scripts/fetch_deps.sh ort-android, or pass -PimOrtDir=...)"
            if (gradle.taskGraph.allTasks.any { it.name.contains("Release") }) throw GradleException(msg)
            logger.warn("warning: $msg; using a placeholder (debug only)")
        }
    }
    doLast {
        if (!ortOk) {
            val url = "https://github.com/microsoft/onnxruntime/blob/v$ortVersion"
            val dir = licenceAssets.get().dir("licences").asFile
            dir.resolve("onnxruntime-LICENSE.txt").writeText("MIT License, Copyright (c) Microsoft Corporation.\n$url/LICENSE\n")
            dir.resolve("onnxruntime-ThirdPartyNotices.txt").writeText("Debug build without the notices file.\n$url/ThirdPartyNotices.txt\n")
        }
    }
}
android.sourceSets["main"].assets.srcDir(licenceAssets)
tasks.named("preBuild") { dependsOn(copyLicences) }
