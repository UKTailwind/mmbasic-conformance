/* svctest.c: a loadable program that tests the loader and the services table, for the conformance suite
   (the plan's tier 3). One source for the PicoMite's SDK and the Colour Maximite 2's: it uses the services the two
   tables share by name, and what only one has is under PMIMG_H or CMM2IMG_H.

     RUN "svctest.app", "abi"                  the table and the start block; data that must have been relocated
     RUN "svctest.app", "args one two three"   the words RUN passed
     RUN "svctest.app", "console"              the console services
     RUN "svctest.app", "getc"                 prints "#CT ASK appkey", then waits 3 s for the key k
     RUN "svctest.app", "time"                 the clocks
     RUN "svctest.app", "memory"               the heap and the firmware's blocks
     RUN "svctest.app", "maths"                double arithmetic and the C library's use of it
     RUN "svctest.app", "files"                every file and directory service, in svc_ft under the current directory
     RUN "svctest.app", "video"                the screen modes and the framebuffer
     RUN "svctest.app", "audio"                the sound stream's fill routine is called at its rate (silence is played)
     RUN "svctest.app", "input"                the keyboard, mouse and gamepad services answer
     RUN "svctest.app", "io A B SDA SCL RX TX SCK ADC"   pins, PWM, I2C, SPI, a serial port: GP numbers free to use
     RUN "svctest.app", "net [IP PORT]"        the network services answer as the Wi-Fi's state says they should;
                                               with the runner's peer at IP:PORT, a line and a datagram go there and back
     RUN "svctest.app", "exit r|x|l N"         ends with N: returned from main, by exit(), by leave() from a call
     RUN "svctest.app", "break"                prints "#CT ASK brk", then takes the Ctrl-C the runner sends
     RUN "svctest.app", "leak GP"              leaves a file open, blocks taken, a pin driven and the mode changed
     RUN "svctest.app", "@file"                the words are the first line of file

   It reports as the BASIC modules do, with the number prefixed by a (the runner counts these apart from the
   module that ran the program), and adds "section pass fail skip" to svctest.res in the current directory, which
   the BASIC driver reads: a section that is not there did not finish.  MIT License. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stddef.h>
#include <math.h>
#include "cmm2.h"

#define HAS(m) (cmm2->size > offsetof(struct cmm2_services, m))
#if !defined(LINK_BASE) && defined(PMIMG_H)
#define LINK_BASE PMIMG_BASE                              /* where build.py links unless told (--base) */
#elif !defined(LINK_BASE)
#define LINK_BASE CMM2IMG_BASE
#endif

static int np, nf, ns, ix;
static const char *sect = "?";

static void say(const char *kind, const char *label, const char *detail) {
    ix++;
    if(detail) printf("#CT %s a%d %s: %s | %s\n", kind, ix, sect, label, detail);
    else printf("#CT %s a%d %s: %s\n", kind, ix, sect, label);
}
static void ok(const char *label, int cond) {
    if(cond) { np++; say("OK", label, NULL); }
    else { nf++; say("FAIL", label, "false"); }
}
static void eq(const char *label, long got, long want) {
    char d[64];
    if(got == want) { np++; say("OK", label, NULL); return; }
    snprintf(d, sizeof(d), "got=%ld want=%ld", got, want);
    nf++;
    say("FAIL", label, d);
}
static void skip(const char *label, const char *why) { ns++; say("SKIP", label, why); }

static void result(const char *name, int p, int f, int s) {
    char b[64];
    int h = cmm2->file_open("svctest.res", CMM2_O_WRITE | CMM2_O_APPEND);
    if(h < 0) return;
    snprintf(b, sizeof(b), "%s %d %d %d\r\n", name, p, f, s);
    cmm2->file_write(h, b, strlen(b));
    cmm2->file_close(h);
}

static void wait_ms(int ms) {
    uint64_t t = cmm2->micros() + (uint64_t)ms * 1000;
    while(cmm2->micros() < t) cmm2->poll();
}

/* ------------------------------------------------------------------------------------------------- abi */
static int target = 1234;
static int *const ptr_to_data = &target;                 /* an address in the data: a relocation */
static const char *const words[] = { "alpha", "beta", "gamma" };
static int f1(void) { return 11; }
static int f2(void) { return 22; }
static int (*const fns[])(void) = { f1, f2 };            /* addresses of code in the data: relocations */

static void s_abi(char *argv0) {
    size_t n = strlen(argv0);
    uint32_t base = cmm2_start->base;
    ok("the table has a version", cmm2->version >= 1);
    ok("its size is a whole number of entries", cmm2->size >= 16 && (cmm2->size - 8) % sizeof(void *) == 0);
    ok("its size covers the services this program uses", HAS(sock_close));
    ok("the start block's table is the one crt0 took", cmm2_start->svc == cmm2);
    ok("the code is in the image the start block names", (uintptr_t)f1 >= base && (uintptr_t)f1 < base + 0x1000000u);
    ok("there is a heap", cmm2_start->heap != NULL && cmm2_start->heap_size >= 65536);
    ok("the heap is aligned to 8", ((uintptr_t)cmm2_start->heap & 7) == 0);
    ok("an application has no BASIC table", cmm2_start->basic == NULL);
    ok("argv[0] is the file's name", n >= 4 && strcmp(argv0 + n - 4, ".app") == 0);
    eq("a pointer to data kept in data", *ptr_to_data, 1234);
    ok("pointers to strings kept in data", strcmp(words[0], "alpha") == 0 && strcmp(words[2], "gamma") == 0);
    eq("pointers to code kept in data", fns[0]() + fns[1](), 33);
    ok("the strings are in the image too", (uintptr_t)words[1] >= base && (uintptr_t)words[1] < base + 0x1000000u);
    printf("#CT INFO svctest base=0x%08lX linked=0x%08lX version=%lu size=%lu built-for=%lu\n", (unsigned long)base,
           (unsigned long)LINK_BASE, (unsigned long)cmm2->version, (unsigned long)cmm2->size,
           (unsigned long)sizeof(struct cmm2_services));
    result("moved", base != LINK_BASE, 0, 0);
}

/* ------------------------------------------------------------------------------------------------- args */
static void s_args(int argc, char **argv) {
    eq("argc", argc, 5);
    if(argc == 5) {
        ok("the first word", strcmp(argv[2], "one") == 0);
        ok("the second word", strcmp(argv[3], "two") == 0);
        ok("the last word", strcmp(argv[4], "three") == 0);
        ok("argv ends with NULL", argv[5] == NULL);
    }
}

/* ------------------------------------------------------------------------------------------------- console */
static void s_console(void) {
    int i, c = 0;
    cmm2->con_puts("#CT INFO written by con_puts\r\n");
    cmm2->con_putc('#'); cmm2->con_putc('C'); cmm2->con_putc('T'); cmm2->con_puts(" INFO by con_putc\r\n");
    cmm2->con_screen(0);
    cmm2->con_puts("#CT INFO with the screen off\r\n");
    cmm2->con_screen(1);
    for(i = 0; i < 64 && c >= 0; i++) c = cmm2->con_getc();   /* whatever was typed before */
    eq("con_getc with no key waiting does not wait", cmm2->con_getc(), -1);
    ok("printf reaches the console", printf("#CT INFO by printf\n") > 0);
}

static void s_getc(void) {
    int c = -1;
    uint64_t end;
    printf("#CT ASK appkey\n");
    end = cmm2->micros() + 3000000;
    while(c < 0 && cmm2->micros() < end) { cmm2->poll(); c = cmm2->con_getc(); }
    eq("con_getc returns the key typed", c, 'k');
}

/* ------------------------------------------------------------------------------------------------- time */
static void s_time(void) {
    uint64_t a, b, last;
    int i, t[6], back = 0;
    last = cmm2->micros();
    for(i = 0; i < 2000; i++) { a = cmm2->micros(); if(a < last) back++; last = a; }
    eq("micros never goes back", back, 0);
    a = cmm2->micros();
    cmm2->delay_us(20000);
    b = cmm2->micros() - a;
    ok("delay_us(20000) takes 20 ms (19.9 to 26)", b >= 19900 && b <= 26000);
    a = cmm2->micros();
    cmm2->delay_us(100);
    b = cmm2->micros() - a;
    ok("delay_us(100) takes 100 us (95 to 400)", b >= 95 && b <= 400);
    ok("cpu_hz is a clock a board could have", cmm2->cpu_hz() >= 48000000u && cmm2->cpu_hz() <= 600000000u);
    cmm2->datetime(t);
    ok("datetime gives a date", t[0] >= 2000 && t[0] <= 2099 && t[1] >= 1 && t[1] <= 12 && t[2] >= 1 && t[2] <= 31);
    ok("datetime gives a time", t[3] >= 0 && t[3] <= 23 && t[4] >= 0 && t[4] <= 59 && t[5] >= 0 && t[5] <= 59);
#ifdef PMIMG_H
    ok("psram_size: this program is in the PSRAM", cmm2->psram_size() >= 1048576u);
#endif
}

/* ------------------------------------------------------------------------------------------------- memory */
static void s_memory(void) {
    uint32_t i, n = 1u << 20, bad = 0;
    uint8_t *m, *m2, *p, *q, buf[64];
    /* a CMM2 G1 lends a program only what is free of BASIC's heap (about 3 MB at its prompt): a 2 MB realloc while
       1 MB is held may then find no room, which is right for it */
    printf("#CT INFO the program's heap is %lu KB\n", (unsigned long)(cmm2_start->heap_size / 1024));
    m = malloc(n);
    ok("malloc of 1 MB", m != NULL);
    if(m) {
        for(i = 0; i < n; i++) m[i] = (uint8_t)(i * 7 + (i >> 8));
        for(i = 0; i < n; i++) if(m[i] != (uint8_t)(i * 7 + (i >> 8))) bad++;
        eq("1 MB written and read back", bad, 0);
        ok("the block is inside the heap", m >= (uint8_t *)cmm2_start->heap && m + n <= (uint8_t *)cmm2_start->heap + cmm2_start->heap_size);
        if(cmm2_start->heap_size < 3 * n + 512u * 1024u) {
            skip("realloc to 2 MB gives a block", "the heap is under 3.5 MB: no room for 1 MB and 2 MB at once");
            skip("and keeps the data", "not asked: see above");
        } else {
            m2 = realloc(m, 2 * n);
            ok("realloc to 2 MB gives a block", m2 != NULL);
            if(m2) {
                ok("and keeps the data", m2[12345] == (uint8_t)(12345 * 7 + (12345 >> 8)) && m2[n - 1] == (uint8_t)((n - 1) * 7 + ((n - 1) >> 8)));
                m = m2;
            } else skip("and keeps the data", "realloc gave no block");
        }
        free(m);                                       /* (the original block, if realloc gave none) */
    }
    p = cmm2->alloc(1000);
    ok("alloc gives a block of MMBasic's heap", p != NULL);
    if(p) {
        for(i = 0, bad = 0; i < 1000; i++) if(p[i]) bad++;
        eq("the block is zeroed", bad, 0);
        ok("it is not in the program's own heap", p < (uint8_t *)cmm2_start->heap || p >= (uint8_t *)cmm2_start->heap + cmm2_start->heap_size);
        memset(p, 0xEE, 1000);
        q = cmm2->alloc(1000);
        ok("a second block is another block", q != NULL && q != p);
        cmm2->release(p);
        if(q) cmm2->release(q);
    }
    ok("alloc of far too much gives NULL", cmm2->alloc(0x40000000u) == NULL);
    for(i = 0; i < 64; i++) buf[i] = (uint8_t)i;
    cmm2->mem_fill(buf + 8, 0xAA, 8);
    ok("mem_fill", buf[7] == 7 && buf[8] == 0xAA && buf[15] == 0xAA && buf[16] == 16);
    cmm2->mem_copy(buf + 32, buf, 8);
    ok("mem_copy", buf[32] == 0 && buf[39] == 7 && buf[40] == 40);
    for(i = 0; i < 16; i++) buf[i] = (uint8_t)i;
    cmm2->mem_move(buf + 2, buf, 8);
    ok("mem_move of overlapping blocks, upwards", buf[2] == 0 && buf[9] == 7 && buf[10] == 10);
    for(i = 0; i < 16; i++) buf[i] = (uint8_t)i;
    cmm2->mem_move(buf, buf + 2, 8);
    ok("mem_move of overlapping blocks, downwards", buf[0] == 2 && buf[7] == 9 && buf[8] == 8);
}

/* ------------------------------------------------------------------------------------------------- maths */
static void s_maths(void) {
    volatile double a = 0.1, b = 0.2, two = 2.0, three = 3.0, one = 1.0;
    volatile float f = 1.5f;
    volatile int64_t big = 123456789012LL;
    char s[40];
    ok("0.1 + 0.2 is 0.3 to a double's precision", fabs(a + b - 0.3) < 1e-15);
    ok("multiply and divide", fabs(one / three * three - 1.0) < 1e-15);
    ok("sqrt", fabs(sqrt(two) - 1.4142135623730951) < 1e-15);
    ok("sin", fabs(sin(one) - 0.8414709848078965) < 1e-15);
    ok("pow", fabs(pow(two, 10.0) - 1024.0) < 1e-12);
    ok("exp and log", fabs(log(exp(two)) - 2.0) < 1e-14);
    ok("atan2", fabs(atan2(one, one) * 4 - 3.141592653589793) < 1e-14);
    ok("float to double and back", (double)f == 1.5 && (float)(a + b) > 0.29f && (float)(a + b) < 0.31f);
    ok("double to integer", (int)(two * 21.7) == 43 && (int64_t)(1e15 + 0.5) == 1000000000000000LL);
    ok("64-bit integer to double", (double)big == 123456789012.0);
    ok("64-bit multiply and divide", big * 1000 / 1000 == big && big % 1000 == 12);
    ok("comparisons", a < b && b > a && a != b && two >= 2.0 && !(three <= two));
    snprintf(s, sizeof(s), "%.6f", 3.14159265358979);
    ok("printf of a double", strcmp(s, "3.141593") == 0);
    snprintf(s, sizeof(s), "%g %e", 0.5, 12345.678);
    ok("printf %g and %e", strcmp(s, "0.5 1.234568e+04") == 0);
    ok("strtod", strtod("2.5", NULL) == 2.5 && strtod("-1e3", NULL) == -1000.0);
}

/* ------------------------------------------------------------------------------------------------- files */
static void s_files(void) {
    static uint8_t buf[1024], back[1024];
    char cwd[300], was[300];
    cmm2_stat st;
    cmm2_dirent de;
    int h, d, i, n, found = 0;
    FILE *f;
    char line[40];
    for(i = 0; i < 1000; i++) buf[i] = (uint8_t)(i * 3 + 1);
    cmm2->file_remove("svc_ft/a.dat");
    cmm2->file_remove("svc_ft/b.dat");
    cmm2->file_remove("svc_ft/c.txt");
    cmm2->file_remove("svc_ft");
    eq("dir_make", cmm2->dir_make("svc_ft"), 0);
    ok("dir_make of one that is there is an error", cmm2->dir_make("svc_ft") < 0);
    ok("file_stat of a directory", cmm2->file_stat("svc_ft", &st) == 0 && st.is_dir);
    h = cmm2->file_open("svc_ft/a.dat", CMM2_O_WRITE | CMM2_O_CREATE);
    ok("file_open to create", h >= 0);
    eq("file_write of 1000 bytes", cmm2->file_write(h, buf, 1000), 1000);
    eq("file_tell after writing", cmm2->file_tell(h), 1000);
    eq("file_size while open", cmm2->file_size(h), 1000);
    eq("file_sync", cmm2->file_sync(h), 0);
    eq("file_close", cmm2->file_close(h), 0);
    ok("file_stat of the file", cmm2->file_stat("svc_ft/a.dat", &st) == 0 && st.size == 1000 && !st.is_dir);
    h = cmm2->file_open("svc_ft/a.dat", CMM2_O_READ);
    ok("file_open to read", h >= 0);
    eq("file_read of 400 bytes", cmm2->file_read(h, back, 400), 400);
    ok("they are the bytes written", memcmp(buf, back, 400) == 0);
    eq("file_seek", cmm2->file_seek(h, 900), 0);
    eq("file_read stops at the end", cmm2->file_read(h, back, 200), 100);
    ok("and gives the last bytes", memcmp(buf + 900, back, 100) == 0);
    eq("file_read at the end gives nothing", cmm2->file_read(h, back, 10), 0);
    cmm2->file_close(h);
    h = cmm2->file_open("svc_ft/a.dat", CMM2_O_WRITE | CMM2_O_APPEND);
    ok("file_open to append", h >= 0);
    eq("file_write appends", cmm2->file_write(h, buf, 10), 10);
    eq("the file is 10 bytes longer", cmm2->file_size(h), 1010);
    cmm2->file_close(h);
    h = cmm2->file_open("svc_ft/a.dat", CMM2_O_READ | CMM2_O_WRITE);
    ok("file_open to read and write", h >= 0);
    cmm2->file_seek(h, 500);
    eq("file_truncate at 500", cmm2->file_truncate(h), 0);
    eq("the file is 500 bytes", cmm2->file_size(h), 500);
    cmm2->file_seek(h, 0);
    eq("file_write in place", cmm2->file_write(h, "ZZ", 2), 2);
    cmm2->file_seek(h, 0);
    cmm2->file_read(h, back, 3);
    ok("and what is after it is untouched", back[0] == 'Z' && back[1] == 'Z' && back[2] == buf[2]);
    cmm2->file_close(h);
    eq("file_rename", cmm2->file_rename("svc_ft/a.dat", "svc_ft/b.dat"), 0);
    ok("the old name is gone", cmm2->file_stat("svc_ft/a.dat", &st) < 0);
    ok("the new name is there", cmm2->file_stat("svc_ft/b.dat", &st) == 0 && st.size == 500);

    d = cmm2->dir_open("svc_ft");
    ok("dir_open", d >= 0);
    n = 0;
    while(d >= 0 && cmm2->dir_read(d, &de) == 1) {
        if(strcmp(de.name, ".") == 0 || strcmp(de.name, "..") == 0) continue;
        n++;
        if(strcasecmp(de.name, "b.dat") == 0 && de.size == 500 && !de.is_dir) found = 1;
    }
    eq("dir_read lists one entry", n, 1);
    ok("with its name and size", found);
    eq("dir_close", cmm2->dir_close(d), 0);
    eq("dir_current", cmm2->dir_current(was, sizeof(was)), 0);
    eq("dir_current with too small a buffer", cmm2->dir_current(cwd, 2), -3);
    eq("dir_change", cmm2->dir_change("svc_ft"), 0);
    cmm2->dir_current(cwd, sizeof(cwd));
    n = strlen(cwd);
    ok("dir_current after it", n > 6 && strcasecmp(cwd + n - 6, "svc_ft") == 0);
    h = cmm2->file_open("b.dat", CMM2_O_READ);
    ok("a relative name is found there", h >= 0);
    cmm2->file_close(h);
    eq("dir_change back", cmm2->dir_change(was), 0);

    ok("file_open of a file that is not there is an error", cmm2->file_open("svc_ft/none.dat", CMM2_O_READ) < 0);
    ok("file_read of a handle that is not open is an error", cmm2->file_read(7, back, 1) < 0);
    ok("file_close of a handle that is not open is an error", cmm2->file_close(7) < 0);
    ok("io_error gives a string", cmm2->io_error() != NULL);

    f = fopen("svc_ft/c.txt", "w");
    ok("fopen to write", f != NULL);
    if(f) { fprintf(f, "line %d\n", 42); ok("fclose", fclose(f) == 0); }
    f = fopen("svc_ft/c.txt", "r");
    ok("fopen to read", f != NULL);
    if(f) { ok("fgets reads what fprintf wrote", fgets(line, sizeof(line), f) && strcmp(line, "line 42\n") == 0); fclose(f); }
    eq("remove through the C library", remove("svc_ft/c.txt"), 0);
    eq("file_remove", cmm2->file_remove("svc_ft/b.dat"), 0);
    eq("file_remove of the empty directory", cmm2->file_remove("svc_ft"), 0);
    ok("it is gone", cmm2->file_stat("svc_ft", &st) < 0);
}

/* ------------------------------------------------------------------------------------------------- video */
static void s_video(void) {
    static const int tries[][2] = { { 2, 4 }, { 3, 4 }, { 5, 8 }, { 1, 1 } };
    static const uint8_t pal[6] = { 0, 0, 0, 255, 255, 255 };
    cmm2_video v;
    uint32_t i, n, bad;
    uint64_t t;
    int m, r, any = 0;
    cmm2->con_screen(0);                                   /* the results must not be drawn on the page being read */
    for(m = 0; m < 4; m++) {
        char label[60];
        memset(&v, 0, sizeof(v));
        r = cmm2->video_mode(tries[m][0], tries[m][1], &v);
        if(r < 0) { printf("#CT INFO video_mode(%d, %d) refused: %d\n", tries[m][0], tries[m][1], r); continue; }
        any++;
        snprintf(label, sizeof(label), "mode %d: a size and a framebuffer", tries[m][0]);
        ok(label, v.fb != NULL && v.width >= 160 && v.height >= 120 && v.bpp == (uint32_t)tries[m][1]);
        snprintf(label, sizeof(label), "mode %d: a line holds its pixels", tries[m][0]);
        ok(label, v.pitch * 8 >= v.width * v.bpp && v.copies >= 1);
        n = v.pitch * v.height;
        for(i = 0, bad = 0; i < n; i++) if(v.fb[i]) bad++;
        snprintf(label, sizeof(label), "mode %d: the page starts cleared", tries[m][0]);
        eq(label, bad, 0);
        for(i = 0; i < n; i++) v.fb[i] = (uint8_t)(i * 5 + 3);
        for(i = 0, bad = 0; i < n; i++) if(v.fb[i] != (uint8_t)(i * 5 + 3)) bad++;
        snprintf(label, sizeof(label), "mode %d: every byte of the framebuffer holds what is written", tries[m][0]);
        eq(label, bad, 0);
        memset(v.fb, 0, n);
        r = cmm2->video_palette(0, 2, pal);
        snprintf(label, sizeof(label), "mode %d: video_palette answers 0 or -1", tries[m][0]);
        ok(label, r == 0 || r == -1);
        t = cmm2->micros();
        cmm2->video_wait();
        snprintf(label, sizeof(label), "mode %d: video_wait returns within 60 ms", tries[m][0]);
        ok(label, cmm2->micros() - t < 60000);
    }
    if(!any) { cmm2->con_screen(1); skip("the screen modes", "no mode was given: no screen for programs on this build"); return; }
    ok("a mode that does not exist is refused", cmm2->video_mode(99, 8, &v) < 0);
    ok("a depth the mode does not have is refused", cmm2->video_mode(2, 7, &v) < 0);
    cmm2->con_screen(1);
}

/* ------------------------------------------------------------------------------------------------- audio */
static volatile int fills;
static void fill(int16_t *buf, uint32_t frames) {         /* silence: it may call no service, so no memset */
    uint32_t i;
    for(i = 0; i < frames * 2; i++) buf[i] = 0;
    fills++;
}
static void s_audio(void) {
    int rate, n, m;
    fills = 0;
    rate = cmm2->audio_start(fill);
    if(rate < 0) {
        char why[40];
        snprintf(why, sizeof(why), "audio_start gave %d", rate);
        skip("the sound stream", why);
        return;
    }
    ok("audio_start gives a rate", rate >= 8000 && rate <= 192000);
    ok("two buffers were asked for before it returned", fills >= 2);
    n = fills;
    wait_ms(500);
    m = fills - n;                                         /* 1024 frames a buffer */
    printf("#CT INFO %d fills in 500 ms at %d Hz\n", m, rate);
    ok("the fill routine is called at the rate's pace (within a third)", m * 1024 * 2 > rate * 2 / 3 && m * 1024 * 2 < rate * 4 / 3);
    cmm2->audio_lock();
    n = fills;
    cmm2->delay_us(60000);
    ok("no fill while it is locked", fills == n);
    cmm2->audio_unlock();
    ok("a second audio_start is refused", cmm2->audio_start(fill) == -2);
    cmm2->audio_stop();
    n = fills;
    wait_ms(150);
    eq("no fill after audio_stop", fills - n, 0);
}

/* ------------------------------------------------------------------------------------------------- input */
static void s_input(void) {
    int k[7], m[4], v[6], x, y, r;
    uint8_t rep[8];
    r = cmm2->keys_held(k);
    ok("keys_held answers 0 to 6 keys", r >= 0 && r <= 6);
    r = cmm2->keys_raw(rep);
    ok("keys_raw answers 0 to 6 keys", r >= 0 && r <= 6);
    r = cmm2->gamepad(1, &x, &y);
    ok("gamepad answers -1 or its buttons", r >= -1);
    ok("gamepad of a channel that does not exist answers -1", cmm2->gamepad(99, NULL, NULL) == -1);
    r = cmm2->gamepad_axes(1, v);
    ok("gamepad_axes answers -1 or its buttons", r >= -1);
    r = cmm2->mouse(m);
    ok("mouse answers 0 or 1", r == 0 || r == 1);
    if(HAS(touch)) {
        r = cmm2->touch(k);
        ok("touch answers -3, 0 or 1", r == -3 || r == 0 || r == 1);
    } else skip("touch", "this firmware's table ends before it");
}

/* ------------------------------------------------------------------------------------------------- io */
static void s_io(int argc, char **argv) {
    int a, b, sda, scl, rx, tx, sck, adc, r;
    uint32_t uv = 0;
    uint8_t out[4] = { 1, 2, 3, 4 }, in[4];
    if(argc < 10) { skip("the pins", "no GP numbers given"); return; }
    a = atoi(argv[2]); b = atoi(argv[3]); sda = atoi(argv[4]); scl = atoi(argv[5]);
    rx = atoi(argv[6]); tx = atoi(argv[7]); sck = atoi(argv[8]); adc = atoi(argv[9]);
    eq("pin_setup as an output", cmm2->pin_setup(a, CMM2_PIN_OUT, CMM2_PULL_NONE), 0);
    cmm2->pin_write(a, 1);
    eq("an output written high reads high", cmm2->pin_read(a), 1);
    cmm2->pin_write(a, 0);
    eq("an output written low reads low", cmm2->pin_read(a), 0);
    eq("pin_setup as an input with a pull-up", cmm2->pin_setup(a, CMM2_PIN_IN, CMM2_PULL_UP), 0);
    eq("it reads high", cmm2->pin_read(a), 1);
    eq("pin_setup to off", cmm2->pin_setup(a, CMM2_PIN_OFF, 0), 0);
    eq("pin_setup of a GP that does not exist", cmm2->pin_setup(200, CMM2_PIN_OUT, 0), -1);
    eq("pin_setup as an analogue input", cmm2->pin_setup(adc, CMM2_PIN_ANALOG, 0), 0);
    r = cmm2->adc_read(adc, &uv);
    ok("adc_read gives a reading and its microvolts", r >= 0 && r <= 65535 && uv <= 3400000u);
    cmm2->pin_setup(adc, CMM2_PIN_OFF, 0);
    eq("pwm_set", cmm2->pwm_set(a, 1000, 32768), 0);
    eq("pwm_stop", cmm2->pwm_stop(a), 0);
    cmm2->pin_setup(a, CMM2_PIN_OFF, 0);
#ifdef PMIMG_H
    eq("bus_pins for I2C2", cmm2->bus_pins(PM_BUS_I2C, 1, sda, scl, 0), 0);
#endif
    eq("i2c_open", cmm2->i2c_open(1, 100, 100), 0);
    r = cmm2->i2c_xfer(1, 0x50, NULL, 0, NULL, 0, 1);
    ok("i2c_xfer to an address where nothing is: a NACK or a timeout", r == 1 || r == 2);
    eq("i2c_close", cmm2->i2c_close(1), 0);
    ok("i2c_xfer on a closed bus is an error", cmm2->i2c_xfer(1, 0x50, NULL, 0, NULL, 0, 1) < 0);
#ifdef PMIMG_H
    eq("bus_pins for SPI", cmm2->bus_pins(PM_BUS_SPI, 0, rx, tx, sck), 0);
#endif
    eq("spi_open", cmm2->spi_open(0, 1000000, 0), 0);
    eq("spi_xfer of 4 bytes", cmm2->spi_xfer(0, out, in, 4), 0);
    eq("spi_close", cmm2->spi_close(0), 0);
    ok("spi_xfer on a closed bus is an error", cmm2->spi_xfer(0, out, in, 4) < 0);
#ifdef PMIMG_H
    eq("bus_pins for COM1", cmm2->bus_pins(PM_BUS_COM, 1, b, a, 0), 0);
#endif
    eq("com_open", cmm2->com_open(1, 9600, 8, 0, 1, 0), 0);
    ok("com_write queues its bytes", cmm2->com_write(1, out, 4) >= 0);
    ok("com_avail answers", cmm2->com_avail(1) >= 0);
    eq("com_connected of a UART", cmm2->com_connected(1), 1);
    eq("com_connected of a port that does not exist", cmm2->com_connected(99), -1);
    eq("com_close", cmm2->com_close(1), 0);
    (void)b;
}

/* ------------------------------------------------------------------------------------------------- net */
/* with "net IP PORT": the runner's peer (tools/peer.py) is there, echoing lines over TCP and datagrams over UDP */
static void s_peer(const char *addr, int port) {
    uint8_t ip[4], buf[64];
    unsigned a, b, c, d;
    int h, st = 0, n = 0, r;
    uint64_t end;
    if(sscanf(addr, "%u.%u.%u.%u", &a, &b, &c, &d) != 4) { skip("the peer", "no address given"); return; }
    ip[0] = (uint8_t)a; ip[1] = (uint8_t)b; ip[2] = (uint8_t)c; ip[3] = (uint8_t)d;
    h = cmm2->sock_open(1);
    ok("sock_connect to the peer starts", h >= 0 && cmm2->sock_connect(h, ip, port) >= 0);
    end = cmm2->micros() + 4000000;
    while(cmm2->micros() < end) { cmm2->net_poll(); st = cmm2->sock_state(h); if(st < 0 || (st & 1)) break; }
    ok("sock_state says it is connected", st > 0 && (st & 1));
    eq("sock_send of a line", cmm2->sock_send(h, (const uint8_t *)"ECHO app\r\n", 10, NULL, 0), 10);
    end = cmm2->micros() + 3000000;
    while(n < 5 && cmm2->micros() < end) {
        cmm2->net_poll();
        r = cmm2->sock_recv(h, buf + n, sizeof(buf) - n, NULL, NULL);
        if(r > 0) n += r;
    }
    ok("sock_recv brings the line back", n == 5 && memcmp(buf, "app\r\n", 5) == 0);
    eq("sock_close of the connection", cmm2->sock_close(h), 0);
    h = cmm2->sock_open(2);
    eq("sock_send of a datagram", cmm2->sock_send(h, (const uint8_t *)"dgram", 5, ip, port), 5);
    end = cmm2->micros() + 2000000;
    n = -11;
    while(n == -11 && cmm2->micros() < end) { cmm2->net_poll(); n = cmm2->sock_recv(h, buf, sizeof(buf), NULL, NULL); }
    ok("sock_recv brings the datagram back", n == 5 && memcmp(buf, "dgram", 5) == 0);
    cmm2->sock_close(h);
    h = cmm2->sock_open(1);
    cmm2->sock_connect(h, ip, port + 1);
    end = cmm2->micros() + 2000000;                         /* (a firewall may drop the attempt: then no error comes
                                                              in this time, but it is never connected) */
    st = 0;
    while(cmm2->micros() < end) { cmm2->net_poll(); st = cmm2->sock_state(h); if(st < 0 || (st & 1)) break; }
    ok("a connection to a port where nothing listens is never made", st < 0 || !(st & 1));
    cmm2->sock_close(h);
}

static void s_net(int argc, char **argv) {
    uint8_t a[16], ip[4];
    int st = cmm2->net_poll(), h, h2;
    ok("net_poll answers 0, 1 or 2", st >= 0 && st <= 2);
    printf("#CT INFO net_poll=%d\n", st);
    if(st == 0) {
        eq("with no Wi-Fi here sock_open says so", cmm2->sock_open(1), -19);
        return;
    }
    h = cmm2->sock_open(1);
    ok("sock_open of a TCP handle", h >= 0 && h <= 7);
    h2 = cmm2->sock_open(2);
    ok("sock_open of a UDP handle is another handle", h2 >= 0 && h2 <= 7 && h2 != h);
    eq("sock_bind of the UDP handle", cmm2->sock_bind(h2, 40123), 0);
    ok("sock_recv with nothing there says nothing yet", cmm2->sock_recv(h2, a, sizeof(a), NULL, NULL) == -11);
    eq("sock_close", cmm2->sock_close(h), 0);
    eq("sock_close of the other", cmm2->sock_close(h2), 0);
    ok("sock_close of a handle that is not open is an error", cmm2->sock_close(h) < 0);
    if(st == 2) {
        memset(a, 0, sizeof(a));
        eq("net_ifconfig", cmm2->net_ifconfig(a), 0);
        ok("it gives an address and a mask", a[0] != 0 && a[4] == 255);
        eq("net_dns of a dotted address", cmm2->net_dns("192.168.1.2", ip), 0);
        ok("is that address", ip[0] == 192 && ip[1] == 168 && ip[2] == 1 && ip[3] == 2);
        if(argc >= 4) s_peer(argv[2], atoi(argv[3]));
    } else skip("net_ifconfig and net_dns", "the Wi-Fi is not joined");
}

/* ------------------------------------------------------------------------------------------------- exit */
static void deep(int n, int code) {
    volatile char pad[32];
    pad[0] = (char)n;
    if(n == 0) { cmm2->leave(code); return; }
    deep(n - 1, code);
    pad[1] = pad[0];
}

/* ------------------------------------------------------------------------------------------------- break */
static void s_break(void) {
    uint64_t end;
    int seen = 0;
    printf("#CT ASK brk\n");
    end = cmm2->micros() + 4000000;
    while(!seen && cmm2->micros() < end) seen = cmm2->poll();
    eq("poll reports the Ctrl-C", seen, 1);
    eq("break_take takes it", cmm2->break_take(), 1);
    eq("and it is then gone", cmm2->break_take(), 0);
    eq("poll no longer reports it", cmm2->poll(), 0);
}

/* ------------------------------------------------------------------------------------------------- leak */
static void s_leak(int argc, char **argv) {
    cmm2_video v;
    int h = cmm2->file_open("svc_leak.tmp", CMM2_O_WRITE | CMM2_O_CREATE);
    cmm2->file_write(h, "left open", 9);
    cmm2->alloc(5000);
    cmm2->alloc(50000);
    if(argc > 2) {
        cmm2->pin_setup(atoi(argv[2]), CMM2_PIN_OUT, 0);
        cmm2->pin_write(atoi(argv[2]), 1);
    }
    cmm2->video_mode(2, 4, &v);
    ok("a file, two blocks, a pin and the mode are left as they are", h >= 0);
}

/* RUN "svctest.app", @file: the words are the first line of file. A CMM2's RUN passes the words as they stand on
   the line, so a BASIC program that keeps them in a variable writes them to a file (the preamble's ct_run). */
static char argline[256], *argwords[24];
static void words_from_file(int *argc, char ***argv) {
    int h = cmm2->file_open((*argv)[1] + 1, CMM2_O_READ), n, k = 1;
    char *p = argline;
    if(h < 0) return;
    n = cmm2->file_read(h, argline, sizeof(argline) - 1);
    cmm2->file_close(h);
    argline[n > 0 ? n : 0] = 0;
    argwords[0] = (*argv)[0];
    while(k < 22) {
        while(*p == ' ') p++;
        if(*p == 0 || *p == '\r' || *p == '\n') break;
        argwords[k++] = p;
        while(*p && *p != ' ' && *p != '\r' && *p != '\n') p++;
        if(*p == 0) break;
        if(*p != ' ') { *p = 0; break; }
        *p++ = 0;
    }
    argwords[k] = NULL;
    *argc = k;
    *argv = argwords;
}

int main(int argc, char **argv) {
    const char *what;
    if(argc == 2 && argv[1][0] == '@') words_from_file(&argc, &argv);
    what = argc > 1 ? argv[1] : "";
    if(strcmp(what, "exit") == 0 && argc > 3) {            /* nothing is printed: the loader's own line is the test */
        int code = atoi(argv[3]);
        if(argv[2][0] == 'x') exit(code);
        if(argv[2][0] == 'l') deep(10, code);
        return code;
    }
    sect = what;
    printf("#CT INFO svctest %s\n", what);
    if(strcmp(what, "abi") == 0) s_abi(argv[0]);
    else if(strcmp(what, "args") == 0) s_args(argc, argv);
    else if(strcmp(what, "console") == 0) s_console();
    else if(strcmp(what, "getc") == 0) s_getc();
    else if(strcmp(what, "time") == 0) s_time();
    else if(strcmp(what, "memory") == 0) s_memory();
    else if(strcmp(what, "maths") == 0) s_maths();
    else if(strcmp(what, "files") == 0) s_files();
    else if(strcmp(what, "video") == 0) s_video();
    else if(strcmp(what, "audio") == 0) s_audio();
    else if(strcmp(what, "input") == 0) s_input();
    else if(strcmp(what, "io") == 0) s_io(argc, argv);
    else if(strcmp(what, "net") == 0) s_net(argc, argv);
    else if(strcmp(what, "break") == 0) s_break();
    else if(strcmp(what, "leak") == 0) s_leak(argc, argv);
    else { printf("#CT INFO svctest: no section \"%s\"\n", what); return 2; }
    result(what, np, nf, ns);
    return 0;
}
