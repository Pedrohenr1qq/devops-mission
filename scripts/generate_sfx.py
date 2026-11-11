#!/usr/bin/env python3
"""
Gerador de Áudio Procedural Chiptune & Cyber SFX para DevOps Mission.
Baseado na skill retro-audio-synth de Crônicas da Reforma.
Usa apenas módulos nativos (wave, struct, math, os).
"""

import math
import os
import struct
import wave

SAMPLE_RATE = 22050

def clamp_sample(val):
    return max(-0.95, min(0.95, float(val)))

def triangle_wave(phase):
    p = phase % 1.0
    return (p * 4.0 - 1.0) if p < 0.5 else (3.0 - p * 4.0)

def pulse_wave(phase, duty=0.5):
    return 1.0 if (phase % 1.0) < duty else -1.0

def sawtooth_wave(phase):
    return 2.0 * (phase % 1.0) - 1.0

def sine_wave(phase):
    return math.sin(phase * 2.0 * math.pi)

def noise(phase):
    # pseudo noise
    return ((math.sin(phase * 12345.67) * 43758.5453) % 2.0) - 1.0

def save_wav(filepath, samples, sample_rate=SAMPLE_RATE):
    os.makedirs(os.path.dirname(os.path.abspath(filepath)), exist_ok=True)
    pcm_bytes = bytearray()
    for s in samples:
        clamped = clamp_sample(s)
        pcm_val = int(round(clamped * 32767))
        pcm_bytes.extend(struct.pack("<h", pcm_val))
    with wave.open(filepath, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sample_rate)
        wf.writeframes(pcm_bytes)
    print(f"  [WAV] Salvo: {filepath} ({len(samples)} amostras, {len(samples)/sample_rate:.2f}s)")

def generate_click():
    duration = 0.04
    total = int(SAMPLE_RATE * duration)
    samples = []
    for i in range(total):
        t = i / SAMPLE_RATE
        env = math.exp(-t * 90.0)
        s = pulse_wave(t * 1200.0, 0.3) * 0.4 + noise(t * 2000.0) * 0.3
        samples.append(s * env)
    return samples

def generate_alert_p1():
    duration = 0.6
    total = int(SAMPLE_RATE * duration)
    samples = []
    for i in range(total):
        t = i / SAMPLE_RATE
        # siren frequency modulation between 650Hz and 950Hz
        freq = 800.0 + 180.0 * math.sin(t * 22.0)
        s = pulse_wave(t * freq, 0.4) * 0.5 + sawtooth_wave(t * (freq * 0.5)) * 0.25
        env = 1.0 if t < 0.5 else (1.0 - (t - 0.5) / 0.1)
        samples.append(s * env)
    return samples

def generate_test_pass():
    # 3 ascending notes: C5, E5, G5
    duration = 0.25
    total = int(SAMPLE_RATE * duration)
    samples = []
    notes = [523.25, 659.25, 783.99]
    step = total // len(notes)
    for i in range(total):
        idx = min(i // step, len(notes) - 1)
        freq = notes[idx]
        t = i / SAMPLE_RATE
        local_t = (i % step) / SAMPLE_RATE
        env = math.exp(-local_t * 18.0)
        s = triangle_wave(t * freq) * 0.6 + pulse_wave(t * freq, 0.25) * 0.25
        samples.append(s * env)
    return samples

def generate_test_fail():
    duration = 0.3
    total = int(SAMPLE_RATE * duration)
    samples = []
    for i in range(total):
        t = i / SAMPLE_RATE
        freq = 300.0 - t * 600.0 # pitch drop
        if freq < 80.0: freq = 80.0
        env = math.exp(-t * 9.0)
        s = sawtooth_wave(t * freq) * 0.5 + pulse_wave(t * (freq * 1.5), 0.7) * 0.3
        samples.append(s * env)
    return samples

def generate_rollback():
    duration = 0.45
    total = int(SAMPLE_RATE * duration)
    samples = []
    for i in range(total):
        t = i / SAMPLE_RATE
        prog = t / duration
        freq = 700.0 * (1.0 - prog * 0.7)
        env = math.sin(prog * math.pi)
        s = sine_wave(t * freq) * 0.5 + noise(t * 1000.0) * (0.3 * (1.0 - prog))
        samples.append(s * env)
    return samples

def generate_ticket_done():
    duration = 0.22
    total = int(SAMPLE_RATE * duration)
    samples = []
    for i in range(total):
        t = i / SAMPLE_RATE
        env = math.exp(-t * 16.0)
        s = triangle_wave(t * 880.0) * 0.5 + pulse_wave(t * 1760.0, 0.5) * 0.2
        samples.append(s * env)
    return samples

def generate_bgm_loop():
    # 8 bars at 120 BPM => 1 beat = 0.5s. 8 bars = 16.0s
    beat_sec = 0.45
    total_beats = 16
    duration = beat_sec * total_beats
    total = int(SAMPLE_RATE * duration)
    samples = []

    # Bassline notes (Am, F, C, G)
    bass_freqs = [
        110.0, 110.0, 110.0, 110.0, # A2
        87.31, 87.31, 87.31, 87.31, # F2
        130.81, 130.81, 130.81, 130.81, # C3
        98.00, 98.00, 98.00, 98.00  # G2
    ]
    # Arpeggio pattern (16th notes = 4 per beat)
    arp_scale = [220.0, 261.63, 329.63, 440.0, 523.25, 440.0, 329.63, 261.63]

    for i in range(total):
        t = i / SAMPLE_RATE
        beat_idx = int(t / beat_sec) % total_beats
        beat_prog = (t % beat_sec) / beat_sec

        # Bass voice (sawtooth + triangle)
        bfreq = bass_freqs[beat_idx]
        bass_env = math.exp(-beat_prog * 4.0)
        bass = (sawtooth_wave(t * bfreq) * 0.35 + triangle_wave(t * (bfreq * 0.5)) * 0.35) * bass_env

        # Arp voice (pulse wave)
        sub_idx = int((t % beat_sec) / (beat_sec / 4.0)) % 8
        arp_freq = arp_scale[sub_idx]
        sub_prog = ((t % (beat_sec / 4.0)) / (beat_sec / 4.0))
        arp_env = math.exp(-sub_prog * 8.0)
        arp = pulse_wave(t * arp_freq, 0.25) * 0.2 * arp_env

        # Hi-hat tick every half beat
        hihat_prog = (t % (beat_sec / 2.0)) / (beat_sec / 2.0)
        hihat = noise(t * 3000.0) * math.exp(-hihat_prog * 35.0) * 0.12

        mix = (bass * 0.5) + (arp * 0.4) + hihat
        samples.append(mix * 0.75)
    return samples

def main():
    print("==> Gerando SFX e BGM para DevOps Mission...")
    save_wav("assets/audio/sfx/click.wav", generate_click())
    save_wav("assets/audio/sfx/alert_p1.wav", generate_alert_p1())
    save_wav("assets/audio/sfx/test_pass.wav", generate_test_pass())
    save_wav("assets/audio/sfx/test_fail.wav", generate_test_fail())
    save_wav("assets/audio/sfx/rollback.wav", generate_rollback())
    save_wav("assets/audio/sfx/ticket_done.wav", generate_ticket_done())
    save_wav("assets/audio/bgm/bgm_ops.wav", generate_bgm_loop())
    print("==> Todos os arquivos de áudio foram sintetizados com sucesso!")

if __name__ == "__main__":
    main()
