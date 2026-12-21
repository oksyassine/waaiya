/* What the nudity model is shown of a frame (im_vision.c: find_pictures, nsfw_views), on drawn screens; no model.
 *   make test-views */
#include "../src/im_vision.c"

enum { W = 296, H = 640 };
static uint8_t px[W * H * 4];
static int bad, checks;

static void check(const char *name, int ok) {
    checks++;
    if (!ok) { bad++; printf("FAIL %s\n", name); }
}

static void put(int x, int y, int r, int g, int b) {
    uint8_t *p = px + ((size_t)y * W + x) * 4;
    p[0] = (uint8_t)r; p[1] = (uint8_t)g; p[2] = (uint8_t)b; p[3] = 255;
}

/* A page: background with lines of text (dark marks, plain rows between the lines). */
static void page(int bg, int ink) {
    unsigned s = 7;
    for (int y = 0; y < H; y++)
        for (int x = 0; x < W; x++) {
            if (x % 5 == 0) s = s * 1103515245u + 12345u;
            int text = y % 12 < 6 && x > 12 && x < W - 30 && (s >> 16) % 3 == 0;
            int c = text ? ink : bg;
            put(x, y, c, c, c);
        }
}

/* A picture over rows y0 .. y1: smooth blobs, brightness differs from any page. line: a straight edge across it. */
static void picture(int y0, int y1, int line) {
    for (int y = y0; y < y1; y++)
        for (int x = 0; x < W; x++) {
            int v = (int)(60 * sin(x * 0.11 + y * 0.02) + 40 * sin(y * 0.07 + x * 0.013));
            int up = line && y >= line ? 70 : 0;
            put(x, y, 120 + v / 2 + up / 2, 90 + v / 3 + up, 110 - v / 2 + up);
        }
}

static int found(int y0, int y1, int n, int (*p)[2]) {
    for (int i = 0; i < n; i++)
        if (abs(p[i][0] - y0) <= 3 && abs(p[i][1] - y1) <= 3) return 1;
    return 0;
}

int main(void) {
    int p[4][2], n;
    for (int dark = 0; dark < 2; dark++) {
        int bg = dark ? 18 : 250, ink = dark ? 210 : 40;
        page(bg, ink);
        n = find_pictures(px, W, H, W * 4, p, 2);
        check("a page of text has no picture", n == 0);
        picture(60, 226, 0);
        n = find_pictures(px, W, H, W * 4, p, 2);
        check("a 16:9 video", found(60, 226, n, p));
        picture(60, 226, 150);
        n = find_pictures(px, W, H, W * 4, p, 2);
        check("a video with a straight line across it stays whole", n > 0 && found(60, 226, 1, p));
        picture(330, 626, 0);
        n = find_pictures(px, W, H, W * 4, p, 2);
        check("two pictures", n == 2 && found(60, 226, n, p) && found(330, 626, n, p));
        page(bg, ink);
        picture(100, 160, 0);
        n = find_pictures(px, W, H, W * 4, p, 2);
        check("a thin banner is not looked at apart", !found(100, 160, n, p));
    }

    /* the views together always show the whole frame, however long it is */
    im_vision v = {0};
    v.prm.nsfw_tiles = 3;
    v.prm.nsfw_pictures = 2;
    float r[MAX_VIEWS][4];
    static const int size[][2] = {{296, 640}, {640, 296}, {640, 360}, {400, 640}, {640, 640}, {640, 480}};
    page(250, 40);
    for (int k = 0; k < (int)(sizeof size / sizeof size[0]); k++) {
        int w = size[k][0], h = size[k][1];
        uint8_t *f = malloc((size_t)w * h * 4);
        for (int i = 0; f && i < w * h * 4; i++) f[i] = px[i % (int)sizeof px];
        if (!f) return 2;
        n = nsfw_views(&v, f, w, h, w * 4, r);
        int all = 1, inside = 1;
        for (int i = 0; i < n; i++)
            inside &= r[i][0] >= 0 && r[i][1] >= 0 && r[i][0] + r[i][2] <= w + 0.5f && r[i][1] + r[i][3] <= h + 0.5f;
        for (int y = 5; y < h; y += 10)
            for (int x = 5; x < w; x += 10) {
                int in = 0;
                for (int i = 0; i < n; i++)
                    in |= x >= r[i][0] && x < r[i][0] + r[i][2] && y >= r[i][1] && y < r[i][1] + r[i][3];
                all &= in;
            }
        check("views cover the whole frame", all);
        check("views stay inside the frame", inside && n >= 1 && n <= MAX_VIEWS);
        free(f);
    }
    v.prm.nsfw_tiles = 0;
    check("nsfw_tiles 0: one look at the whole frame", nsfw_views(&v, px, W, H, W * 4, r) == 1 && r[0][3] == H);

    /* the setting switched off and on forgets where the last immodest picture was */
    v.policy = IM_VISION_NSFW;
    v.stream[3].hot[2] = 0.5f;
    im_vision_set_policy(&v, IM_VISION_WOMEN);
    check("switching the setting forgets the last find", v.stream[3].hot[2] == 0);

    printf("%d of %d checks passed\n", checks - bad, checks);
    return bad != 0;
}
