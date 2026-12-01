"""Original synthesis for #320, no recordings or external voice inputs.

Dry bone/wood/plate/leaf reactions; explicitly mono PCM, non-looping, Effects.
No normalization of existing files; peak of each authored mix is bounded.
"""
import hashlib
import json
import math
from pathlib import Path
import random
import struct
import wave
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'audio/hollows-grove-v1'
RATE=44100


def sound(kind,reaction,seed):
    rng=random.Random(seed)
    duration=(.95 if reaction=='death' else .48)+(0.25 if kind=='root-brute' else 0)
    base={'shelfbound':133,'fallen-explorer':167,'root-brute':68,'hollow-sentinel':108,'flower-knight':222}[kind]
    strikes=[(.014,1.0),(.07,.4),(.13,.25)] if reaction=='hurt' else [(.02,.8),(.14,.5),(.31,.35),(.56,.18)]
    values=[];low=0.0;phase=0.0
    for i in range(int(duration*RATE)):
        t=i/RATE;u=t/duration;noise=rng.uniform(-1,1);low=.93*low+.07*noise
        freq=base*(1.0-.32*u)*(1+.055*math.sin(t*79))
        phase+=math.tau*freq/RATE
        breath=(noise-low)*.10*math.exp(-t*5)
        groan=(math.sin(phase)+.28*math.sin(phase*1.97))*.065*math.exp(-t*4)*(1+.3*math.sin(t*141))
        clacks=0.0
        for start,amp in strikes:
            x=t-start
            if x>=0:
                decay=math.exp(-x*(38 if kind=='shelfbound' else 20))
                clacks+=amp*decay*(noise*.12+math.sin(x*math.tau*freq*3.17)*.06)
        if kind=='root-brute':value=groan*1.8+low*.8*math.exp(-t*3)+clacks*.8
        elif kind=='hollow-sentinel':value=clacks+math.sin(phase*3.81)*math.exp(-t*7)*.035+low*.22*math.exp(-t*4)
        elif kind=='flower-knight':value=breath*.7+clacks*.5+math.sin(phase*4.27)*math.exp(-t*10)*.025
        else:value=groan*.5+breath+clacks
        fade=min(1,t/.006,(duration-t)/.035)
        values.append(max(-.72,min(.72,value*fade)))
    return values


def main():
    OUT.mkdir(parents=True,exist_ok=True);rows=[]
    for k,kind in enumerate(['shelfbound','fallen-explorer','root-brute','hollow-sentinel','flower-knight']):
        for r,reaction in enumerate(['hurt','death']):
            seed=32000+k*10+r;values=sound(kind,reaction,seed);path=OUT/(kind+'-'+reaction+'.wav')
            with wave.open(str(path),'wb') as out:
                out.setparams((1,2,RATE,len(values),'NONE','not compressed'))
                out.writeframes(struct.pack('<'+'h'*len(values),*(round(v*32767) for v in values)))
            peak=max(abs(v) for v in values);rms=math.sqrt(sum(v*v for v in values)/len(values))
            rows.append({'creature':kind,'reaction':reaction,'file':'res://'+path.relative_to(ROOT).as_posix(),'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'seed':seed,'seconds':len(values)/RATE,'peak_dbfs':20*math.log10(peak),'rms_dbfs':20*math.log10(rms),'sample_rate':RATE,'channels':1,'loop':False,'bus':'Effects','source':'Original deterministic synthesis, no third-party audio, voice recording, private material or external service.'})
    manifest={'issue':320,'assets':rows,'recipe':'tools/hollows_grove/audio.py','recipe_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),'status':'New candidate reactions for listening review; not connected to Sounds.creature. Fairy has no combat reactions. Existing sounds unchanged.'}
    (OUT/'catalog.json').write_text(json.dumps(manifest,indent=2)+'\n')
    path=ROOT/'art/enemies/hollows-grove-v1/catalog.json';data=json.loads(path.read_text())
    for row in data['assets']:
        row['audio']={a['reaction']:a['file'] for a in rows if a['creature']==row['id']}
    path.write_text(json.dumps(data,indent=2)+'\n')
    print('Original reaction candidates:',len(rows),'no clipping; mono 44.1kHz PCM16.')


if __name__=='__main__':main()
