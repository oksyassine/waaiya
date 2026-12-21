# islamic-mute: engine (C11 + ONNX Runtime C API), CLI and LADSPA plugin.
ORT     ?= third_party/onnxruntime
CC      ?= gcc
# Optional local sysroot (third_party/sysroot) when libc6-dev is not installed system-wide.
SYSROOT ?= $(if $(wildcard third_party/sysroot/usr/include/stdio.h),third_party/sysroot)
SYSFLAG  = $(if $(SYSROOT),--sysroot=$(SYSROOT))
CFLAGS  ?= -O2 -g -Wall -Wextra -std=c11 -D_POSIX_C_SOURCE=200809L
CFLAGS  += $(SYSFLAG) -Iengine/include -I$(ORT)/include -fvisibility=hidden -fPIC
LDLIBS   = -L$(ORT)/lib -lonnxruntime -lm
# with the local sysroot, ONNX Runtime's C++ runtime dependencies are still the system's
LDLIBS  += $(if $(SYSROOT),-Wl$(comma)-rpath-link$(comma)/usr/lib/x86_64-linux-gnu)
comma   := ,
BUILD    = build

all: $(BUILD)/im-process $(BUILD)/im-caption $(BUILD)/im-music-scan $(BUILD)/im-stream $(BUILD)/islamic_mute_ladspa.so $(BUILD)/im-pulse $(BUILD)/libimvision.so \
     $(BUILD)/im-blur

# im-pulse loads libpulse.so.0 at run time (cli/pulse_dl.h), so it builds without libpulse-dev.
pulse: $(BUILD)/im-pulse

$(BUILD):
	mkdir -p $(BUILD)
	cp -P $(ORT)/lib/libonnxruntime.so* $(BUILD)/

ENGINE_OBJ = $(BUILD)/im_engine.o $(BUILD)/im_detector.o
MUSIC_OBJ = $(BUILD)/im_music.o

$(BUILD)/im_engine.o: engine/src/im_engine.c engine/include/im_engine.h engine/src/im_detector.h | $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/im_detector.o: engine/src/im_detector.c engine/src/im_detector.h | $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/im_music.o: engine/src/im_music.c engine/include/im_music.h engine/src/im_detector.h | $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

# "Check for music" tags of a file (the evaluation on the server: models/music/eval_scan.py)
$(BUILD)/im-music-scan: cli/im_music_scan.c cli/wav.c $(MUSIC_OBJ) $(BUILD)/im_detector.o
	$(CC) $(CFLAGS) -Icli $^ -o $@ $(LDLIBS) -Wl,-rpath,'$$ORIGIN'

VISION_SRC = engine/src/im_vision.c engine/src/im_cover.c

# Screen blur (models/vision): shared library, used by the Python scorer (models/vision/eval_blur.py) via ctypes.
$(BUILD)/libimvision.so: $(VISION_SRC) engine/include/im_vision.h | $(BUILD)
	$(CC) $(CFLAGS) -shared $(VISION_SRC) -o $@ $(LDLIBS) -Wl,-rpath,'$$ORIGIN' -Wl,--no-undefined

# Desktop screen blur (linux/blur): X11 / Wayland libraries are loaded at run time (dlopen), so it builds without
# their -dev packages and starts on systems without them.
BLUR_SRC = linux/blur/im_blur.c linux/blur/blur_core.c linux/blur/blur_sys_posix.c linux/blur/x11.c linux/blur/portal.c linux/blur/layer.c
BLUR_HDR = $(wildcard linux/blur/*.h) engine/include/im_vision.h

$(BUILD)/im-blur: $(BLUR_SRC) $(VISION_SRC) $(BLUR_HDR) | $(BUILD)
	$(CC) $(CFLAGS) -pthread -Ilinux/blur $(BLUR_SRC) $(VISION_SRC) -o $@ $(LDLIBS) -ldl -Wl,-rpath,'$$ORIGIN'

# make build/test-cover && build/test-cover   (the blur tracker; no model needed)
# What the nudity model is shown of a frame (picture finder, tiles); includes im_vision.c, runs no model
$(BUILD)/test-views: engine/test/test_views.c engine/src/im_vision.c engine/include/im_vision.h | $(BUILD)
	$(CC) $(CFLAGS) engine/test/test_views.c -o $@ $(LDLIBS) -Wl,-rpath,'$$ORIGIN'

test-views: $(BUILD)/test-views
	$(BUILD)/test-views

$(BUILD)/test-cover: engine/test/test_cover.c engine/src/im_cover.c engine/include/im_vision.h | $(BUILD)
	$(CC) $(CFLAGS) -Iengine/include engine/test/test_cover.c engine/src/im_cover.c -o $@ -lm

$(BUILD)/test-blur-core: linux/blur/test_blur_core.c linux/blur/blur_core.c $(BLUR_HDR) | $(BUILD)
	$(CC) $(CFLAGS) -Ilinux/blur linux/blur/test_blur_core.c linux/blur/blur_core.c -o $@ -lm

test-blur: $(BUILD)/test-blur-core
	$(BUILD)/test-blur-core

# The hand-written X11 / PipeWire / Wayland declarations against the real headers (needs the -dev packages: CI).
check-blur-abi:
	$(CC) $(CFLAGS) -Wno-enum-compare -Ilinux/blur $(BLUR_ABI_CFLAGS) -fsyntax-only linux/blur/abi_check.c

$(BUILD)/test-detector: engine/test/test_detector.c $(ENGINE_OBJ)
	$(CC) $(CFLAGS) -Iengine/src -Icli $^ cli/wav.c -o $@ $(LDLIBS) -Wl,-rpath,'$$ORIGIN'

# make build/test-mono && build/test-mono models/dfn3/dfn3_stream_int8.onnx
$(BUILD)/test-mono: engine/test/test_mono.c $(ENGINE_OBJ)
	$(CC) $(CFLAGS) -D_GNU_SOURCE $^ -o $@ $(LDLIBS) -Wl,-rpath,'$$ORIGIN'

# make build/test-failclosed && build/test-failclosed models/dfn3/dfn3_stream_int8.onnx
$(BUILD)/test-failclosed: engine/test/test_failclosed.c $(ENGINE_OBJ)
	$(CC) $(CFLAGS) -D_GNU_SOURCE $^ -o $@ $(LDLIBS) -Wl,-rpath,'$$ORIGIN'

$(BUILD)/im-process: cli/im_process.c cli/wav.c $(ENGINE_OBJ)
	$(CC) $(CFLAGS) -Icli $^ -o $@ $(LDLIBS) -Wl,-rpath,'$$ORIGIN'

$(BUILD)/im-stream: cli/im_stream.c $(ENGINE_OBJ)
	$(CC) $(CFLAGS) $^ -o $@ $(LDLIBS) -Wl,-rpath,'$$ORIGIN'

$(BUILD)/im-pulse: cli/im_pulse.c cli/pulse_dl.h cli/rt_dl.h $(ENGINE_OBJ)
	$(CC) $(CFLAGS) -pthread $(filter %.c %.o,$^) -o $@ $(LDLIBS) -ldl -Wl,-rpath,'$$ORIGIN'

$(BUILD)/islamic_mute_ladspa.so: linux/ladspa/im_ladspa.c $(ENGINE_OBJ)
	$(CC) $(CFLAGS) -shared $^ -o $@ $(LDLIBS) -Wl,-rpath,'$$ORIGIN' -Wl,--no-undefined

# Live captions (docs/CAPTIONS.md): speech to text (ASR contract), caption lines, and the im-caption CLI.
CAPTIONS_OBJ = $(BUILD)/im_asr.o $(BUILD)/im_ctc.o $(BUILD)/im_captions.o

$(BUILD)/im_asr.o: engine/src/im_asr.c engine/include/im_captions.h engine/src/im_ctc.h engine/src/im_path.h | $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/im_ctc.o: engine/src/im_ctc.c engine/src/im_ctc.h | $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/im_captions.o: engine/src/im_captions.c engine/include/im_captions.h engine/src/im_ctc.h | $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

# im-caption -a asr.onnx [-m voice.onnx] in.wav
$(BUILD)/im-caption: cli/im_caption.c cli/wav.c $(CAPTIONS_OBJ) $(ENGINE_OBJ)
	$(CC) $(CFLAGS) -Icli $^ -o $@ $(LDLIBS) -Wl,-rpath,'$$ORIGIN'

$(BUILD)/test-captions: engine/test/test_captions.c $(CAPTIONS_OBJ)
	$(CC) $(CFLAGS) -Iengine/src $^ -o $@ $(LDLIBS) -Wl,-rpath,'$$ORIGIN'

$(BUILD)/test-asr: engine/test/test_asr.c $(CAPTIONS_OBJ)
	$(CC) $(CFLAGS) -Iengine/src $^ -o $@ $(LDLIBS) -Wl,-rpath,'$$ORIGIN'

# The ASR runs on a tiny made-up model (models/asr/make_test_model.py, needs python3 with onnx and numpy).
$(BUILD)/test_asr.onnx: models/asr/make_test_model.py | $(BUILD)
	python3 models/asr/make_test_model.py $(BUILD)

test-captions: $(BUILD)/test-captions $(BUILD)/test-asr $(BUILD)/test_asr.onnx
	$(BUILD)/test-captions
	$(BUILD)/test-asr $(BUILD)

# test shim: refuses internet sockets (linux/test_no_network.sh); exported symbols, so not $(CFLAGS)
$(BUILD)/no-network.so: linux/no_network.c | $(BUILD)
	$(CC) $(SYSFLAG) -O2 -Wall -Wextra -shared -fPIC $< -o $@ -ldl

clean:
	rm -rf $(BUILD)

.PHONY: all clean pulse test-blur test-views check-blur-abi test-captions
