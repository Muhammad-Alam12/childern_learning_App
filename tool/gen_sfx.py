import math, random, struct, wave
SR = 22050
def write(name, samples):
    peak = max(1e-6, max(abs(s) for s in samples))
    g = 0.8 / peak
    with wave.open(name, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b''.join(struct.pack('<h', int(max(-1, min(1, s * g)) * 32767)) for s in samples))
def bell(f, dur, start=0.0, total=None, amp=1.0, decay=6.0, buf=None):
    n0 = int(start * SR)
    for i in range(int(dur * SR)):
        t = i / SR
        env = math.exp(-decay * t) * min(1, t * 400)
        v = amp * env * (math.sin(2*math.pi*f*t) + 0.35*math.sin(2*math.pi*2*f*t) + 0.12*math.sin(2*math.pi*3.01*f*t))
        if n0 + i < len(buf): buf[n0 + i] += v
def blank(sec): return [0.0] * int(sec * SR)
# tap: soft pop
b = blank(0.09)
for i in range(len(b)):
    t = i / SR; f = 900 - 3000 * t
    b[i] = math.sin(2*math.pi*f*t) * math.exp(-45*t) * min(1, t*800)
write('tap.wav', b)
# correct: bright two-note chime (E6, A6)
b = blank(0.6); bell(1318.5, 0.6, 0, buf=b, decay=7); bell(1760, 0.5, 0.09, buf=b, decay=7)
write('correct.wav', b)
# try again: gentle low "hmm-mm" (no buzzer)
b = blank(0.45); bell(392, 0.3, 0, buf=b, amp=0.8, decay=9); bell(330, 0.35, 0.14, buf=b, amp=0.8, decay=9)
write('try_again.wav', b)
# success: C5 E5 G5 C6 arpeggio + sparkle
b = blank(1.3)
for k, f in enumerate([523.25, 659.25, 783.99, 1046.5]): bell(f, 0.9, k*0.11, buf=b, decay=4)
random.seed(3)
for k in range(10): bell(random.choice([2093, 2637, 3136]), 0.25, 0.45 + k*0.06, buf=b, amp=0.25, decay=14)
write('success.wav', b)
# sticker: upward sparkle glissando
b = blank(0.5)
for k in range(8): bell(1200 * (2 ** (k/8)), 0.25, k*0.035, buf=b, amp=0.6, decay=12)
write('sticker.wav', b)
# page: soft swish (filtered noise)
b = blank(0.25); y = 0.0; random.seed(7)
for i in range(len(b)):
    t = i / SR; y += 0.08 * (random.uniform(-1, 1) - y)
    b[i] = y * math.sin(math.pi * t / 0.25)
write('page.wav', b)
# grow: rising whistle
b = blank(0.6)
ph = 0
for i in range(len(b)):
    t = i / SR; f = 500 + 900 * t / 0.6; ph += 2*math.pi*f/SR
    b[i] = math.sin(ph) * math.sin(math.pi * t / 0.6) * 0.7
write('grow.wav', b)
