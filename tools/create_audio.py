"""Original deterministic score and effects; no samples or copied melodies."""
from pathlib import Path
import math, wave
import numpy as np

OUT = Path(__file__).resolve().parents[1] / 'assets/audio'
OUT.mkdir(parents=True, exist_ok=True)
SR = 22050

def save(name, signal):
    peak = max(1., float(np.max(np.abs(signal))) / .87)
    pcm = (np.clip(signal / peak, -.98, .98) * 32767).astype('<i2')
    with wave.open(str(OUT / f'{name}.wav'), 'wb') as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes(pcm.tobytes())

def note(buffer, start, duration, midi, volume=.15, bell=False):
    n = min(int(duration*SR), len(buffer)-int(start*SR))
    if n <= 0: return
    t = np.arange(n)/SR
    hz = 440*2**((midi-69)/12)
    attack = np.minimum(1, t/(.012 if bell else .16))
    release = np.minimum(1, (duration-t)/(.3 if bell else .6))
    envelope = attack*release*np.exp(-t*(1.7 if bell else .24))
    tone = np.sin(2*np.pi*hz*t) + .20*np.sin(2*np.pi*hz*2*t)*np.exp(-2*t)
    if bell: tone += .11*np.sin(2*np.pi*hz*3*t)*np.exp(-3*t)
    buffer[int(start*SR):int(start*SR)+n] += tone*envelope*volume

melody = [76,79,83,81,79,76,74,71,72,76,79,76,74,72,71,67,
          69,72,76,79,76,74,72,69,71,74,79,81,79,76,74,71]
for name, shift, tempo in [('coast',0,84),('forest',-5,78),('chapel',2,80),('garden',0,72)]:
    beat=60/tempo; length=64*beat
    signal=np.zeros(int(length*SR))
    chords=[[48,55,60,64],[45,52,57,60],[41,48,53,57],[43,50,55,59]]
    for bar in range(16):
        chord=chords[bar%4]
        for key in chord: note(signal,bar*4*beat,4*beat,key+shift,.055)
        for j in range(4): note(signal,(bar*4+j)*beat,2*beat,chord[j]+12+shift,.09,True)
        note(signal,bar*4*beat+beat*.5,2.7*beat,melody[bar*2]+shift,.17,True)
        note(signal,bar*4*beat+beat*2.5,1.4*beat,melody[bar*2+1]+shift,.13,True)
    # short edge fades make the phrase boundary click-free
    fade=int(.08*SR); signal[:fade]*=np.linspace(0,1,fade); signal[-fade:]*=np.linspace(1,0,fade)
    save(name,signal)
for name, notes in [('star',[79,83,86,91]),('gift',[76,83]),('checkpoint',[72,76,79]),('jump',[76]),('dash',[81]),('attack',[67,79]),('hurt',[55,50]),('land',[48]),('lantern',[72,79,84]),('exit',[72,76,79,84])]:
    signal=np.zeros(int((len(notes)*.09+.55)*SR))
    for j,key in enumerate(notes): note(signal,j*.09,.5,key,.23,True)
    save(name,signal)
print('Created four original 64-beat loops and ten effects at 22050 Hz.')
