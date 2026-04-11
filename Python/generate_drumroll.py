# load packages needed 
import numpy as np
import subprocess

sr = 44100
duration = 3.6
t = np.linspace(0, duration, int(sr * duration), endpoint=False)
audio = np.zeros_like(t)

rng = np.random.default_rng(777)

# Drum roll: short snare-like bursts that accelerate slightly
n_hits = 50
hit_times = np.linspace(0.03, 2.35, n_hits) ** 1.045
hit_times = hit_times / hit_times.max() * 2.35

for i, ht in enumerate(hit_times):
    start = int(ht * sr)
    burst_len = int((0.045 - 0.022 * (i / (n_hits - 1))) * sr)
    burst_len = max(burst_len, int(0.010 * sr))
    bt = np.arange(burst_len) / sr

    noise = rng.normal(0, 1, burst_len)
    noise_hp = np.concatenate([[0], np.diff(noise)])

    # Snare body
    body = (
        0.70 * np.sin(2 * np.pi * 190 * bt) +
        0.30 * np.sin(2 * np.pi * 330 * bt)
    )

    env = np.exp(-bt * 42)
    hit = (0.60 * noise_hp + 0.28 * body) * env

    end = min(start + burst_len, len(audio))
    audio[start:end] += hit[:end - start]

# Better cymbal crash: mostly shaped noise, very little tonal content
ht = 2.55
start = int(ht * sr)
burst_len = int(1.45 * sr)
bt = np.arange(burst_len) / sr

# Base white noise
n = rng.normal(0, 1, burst_len)

# FFT-domain shaping to emphasize cymbal-like bright bands
spec = np.fft.rfft(n)
freqs = np.fft.rfftfreq(burst_len, 1 / sr)

shape = np.zeros_like(freqs)

# Broad high-frequency wash
shape += 0.80 * np.exp(-0.5 * ((freqs - 5000) / 3200) ** 2)
shape += 0.55 * np.exp(-0.5 * ((freqs - 9000) / 2600) ** 2)

# Narrow inharmonic resonant bands for metallic texture
for cf, bw, amp in [
    (700, 120, 0.10),
    (1100, 180, 0.12),
    (1700, 220, 0.14),
    (2600, 300, 0.18),
    (3900, 380, 0.22),
    (5600, 500, 0.24),
    (7800, 700, 0.20),
    (10500, 1000, 0.16),
]:
    shape += amp * np.exp(-0.5 * ((freqs - cf) / bw) ** 2)

# Roll off lows hard so it doesn't sound like a gong/tom
low_cut = 1 / (1 + np.exp(-(freqs - 1200) / 120))
shape *= low_cut

# Add a slight jaggedness to avoid smooth synth tone
shape *= (0.92 + 0.16 * rng.random(len(shape)))

crash_noise = np.fft.irfft(spec * shape, n=burst_len)

# Small transient "stick" component
stick = rng.normal(0, 1, burst_len)
stick_hp = np.concatenate([[0], np.diff(stick)])

# Tiny metallic ring, kept subtle
ring = np.zeros_like(bt)
for f, a in [(930, 0.04), (1510, 0.035), (2380, 0.03), (4120, 0.025)]:
    ring += a * np.sin(2 * np.pi * f * bt + rng.uniform(0, 2*np.pi))

# Envelopes: sharp onset, long wash decay
attack = 1 - np.exp(-bt * 320)
wash_env = attack * np.exp(-bt * 1.7)
stick_env = np.exp(-bt * 95)
ring_env = attack * np.exp(-bt * 2.8)

# Subtle shimmer modulation
shimmer = 1 + 0.04 * np.sin(2 * np.pi * 7.0 * bt) + 0.02 * np.sin(2 * np.pi * 11.5 * bt)

cymbal = (
    0.78 * crash_noise * wash_env * shimmer +
    0.14 * stick_hp * stick_env +
    0.06 * ring * ring_env
)

# Normalize local crash before mixing
cymbal /= max(np.max(np.abs(cymbal)), 1e-9)
cymbal *= 0.92

end = min(start + burst_len, len(audio))
audio[start:end] += cymbal[: end - start]

# A little room / echo
delay = int(0.055 * sr)
wet = audio.copy()
for k, gain in [(delay, 0.18), (2 * delay, 0.10), (4 * delay, 0.06)]:
    wet[k:] += audio[:-k] * gain
audio = wet

# Normalize, fade, soften
audio /= max(np.max(np.abs(audio)), 1e-9)
fade_len = int(0.45 * sr)
audio[-fade_len:] *= np.linspace(1, 0, fade_len)
audio = np.tanh(1.55 * audio) / np.tanh(1.55)
audio *= 0.95

pcm = np.int16(np.clip(audio, -1, 1) * 32767)

# export to the location needed by Shiny 
outfile = "Shiny/www/drum_roll.mp3"
cmd = [
    "ffmpeg", "-y",
    "-f", "s16le",
    "-ar", str(sr),
    "-ac", "1",
    "-i", "pipe:0",
    "-codec:a", "libmp3lame",
    "-qscale:a", "2",
    outfile
]
result = subprocess.run(cmd, input=pcm.tobytes(), capture_output=True)

if result.returncode != 0:
    raise RuntimeError(result.stderr.decode("utf-8", errors="ignore"))

print(f"Created {outfile}")
