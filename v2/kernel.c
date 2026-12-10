/* Arians OS kernel, built by Joseph */

#define WHITE  0x07
#define TITLE  0x1A
#define LINE   0x02
#define ORANGE 0x0C

static volatile unsigned short *screen = (unsigned short *)0xB8000;
static int row, col;

/* talking to hardware */
static void outb(unsigned short port, unsigned char value) {
    __asm__ volatile("outb %0, %1" : : "a"(value), "Nd"(port));
}
static unsigned char inb(unsigned short port) {
    unsigned char value;
    __asm__ volatile("inb %1, %0" : "=a"(value) : "Nd"(port));
    return value;
}

/* screen */
static void draw(int r, int c, char ch, int colour) {
    screen[r * 80 + c] = (unsigned char)ch | (colour << 8);
}
static void move_cursor(void) {
    int pos = row * 80 + col;
    outb(0x3D4, 14); outb(0x3D5, pos >> 8);
    outb(0x3D4, 15); outb(0x3D5, pos & 0xFF);
}
static void scroll(void) {          /* the title bar stays put */
    for (int i = 2 * 80; i < 24 * 80; i++) screen[i] = screen[i + 80];
    for (int c = 0; c < 80; c++) draw(24, c, ' ', WHITE);
    row = 24;
}
static void put(char ch, int colour) {
    if (ch == '\n') { col = 0; row++; }
    else { draw(row, col, ch, colour); col++; }
    if (col == 80) { col = 0; row++; }
    if (row == 25) scroll();
    move_cursor();
}
static void print(const char *text) {
    while (*text) put(*text++, WHITE);
}
static void clear(void) {
    for (int r = 0; r < 25; r++)
        for (int c = 0; c < 80; c++) draw(r, c, ' ', r ? WHITE : TITLE);
    const char *title = "  ARIANS OS";
    for (int c = 0; title[c]; c++) draw(0, c, title[c], TITLE);
    for (int c = 0; c < 80; c++) draw(1, c, (char)0xC4, LINE);
    row = 2; col = 0;
    move_cursor();
}

/* your colours: slot, red, green, blue (0-63) */
static void set_colour(int slot, int r, int g, int b) {
    outb(0x3C8, slot); outb(0x3C9, r); outb(0x3C9, g); outb(0x3C9, b);
}
static void theme(void) {
    set_colour(0, 4, 4, 4);         /* carbon black */
    set_colour(1, 7, 7, 6);         /* dark moss gray */
    set_colour(2, 11, 12, 10);      /* graphite olive */
    set_colour(7, 61, 61, 60);      /* off-white */
    set_colour(58, 51, 63, 0);      /* acid lime */
    set_colour(60, 63, 23, 14);     /* signal orange */
}

/* keyboard: wait for a key press and turn it into a letter */
static char get_key(void) {
    static const char keys[58] =
        "\0\0" "1234567890-=" "\b\0" "qwertyuiop[]" "\n\0"
        "asdfghjkl;'`" "\0\\" "zxcvbnm,./" "\0\0\0 ";
    for (;;) {
        if (!(inb(0x64) & 1)) continue;
        unsigned char code = inb(0x60);
        if (code < 58 && keys[code]) return keys[code];
    }
}

static int same(const char *a, const char *b) {
    while (*a && *a == *b) { a++; b++; }
    return *a == *b;
}

/* ---- your commands ---- */
static void run(const char *cmd) {
    if (same(cmd, "")) return;
    else if (same(cmd, "hi"))    print("Hello, I am Joseph\n");
    else if (same(cmd, "name"))  print("My creator is Joseph\n");
    else if (same(cmd, "car"))   print("Otieno\n");
    else if (same(cmd, "about")) print("Arians OS: fast, light, private, clear.\nNow written in C!\n");
    else if (same(cmd, "help"))  print("Commands: hi name car about cls help reboot\n");
    else if (same(cmd, "cls"))   clear();
    else if (same(cmd, "reboot")) outb(0x64, 0xFE);
    else print("Unknown command\n");
}

__attribute__((section(".text.start")))
void start(void) {
    char line[64];
    int length = 0;
    theme();
    clear();
    print("Welcome to Arians OS!\n");
    put('>', ORANGE); put(' ', WHITE);
    for (;;) {
        char key = get_key();
        if (key == '\n') {
            line[length] = 0;
            put('\n', WHITE);
            run(line);
            length = 0;
            put('>', ORANGE); put(' ', WHITE);
        } else if (key == '\b') {
            if (length > 0) {
                length--;
                if (col == 0) { row--; col = 80; }
                col--;
                draw(row, col, ' ', WHITE);
                move_cursor();
            }
        } else if (length < 63) {
            line[length++] = key;
            put(key, WHITE);
        }
    }
}
