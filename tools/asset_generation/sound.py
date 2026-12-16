"""Render the forest score and effects. Run from project root."""
import numpy as np, subprocess
from scipy.signal import butter,sosfilt
sr=32000
rng=np.random.default_rng(82)
def t(sec): return np.arange(round(sec*sr))/sr
def save(name,x,amp=.7):
    x=np.asarray(x)
    x=x/max(.01,np.max(abs(x)))*amp
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(sr),'-ac','1','-i','-','-c:a','libvorbis','-q:a','4','assets/audio/'+name+'.ogg'],input=x.astype('f').tobytes(),check=True)
def tone(m,secs,soft=0):
    a=t(secs)
    b=2*np.pi*a*440*2**((m-69)/12)
    env=(1-np.exp(-a*(7 if soft else 105)))*np.exp(-a*(.62 if soft else 2.7))*np.minimum(1,(secs-a)*6)
    return env*(np.sin(b+.022*np.sin(28*a))+.31*np.sin(2.003*b)+.12*np.sin(3.01*b)+.061*np.sin(4.07*b))
def mix(buf,at,x):
    i=round(at*sr)%len(buf)
    n=min(len(buf)-i,len(x))
    buf[i:i+n]+=x[:n]
    if n<len(x):buf[:len(x)-n]+=x[n:]
score=t(48)*0
chords=[[50,57,62,66,69],[45,52,61,64,69],[47,54,62,66,69],[43,50,59,62,69],[50,57,62,66,71],[42,49,57,61,64],[43,50,59,62,67],[45,52,57,62,64]]
song=[81,78,76,74,0,76,81,0,83,81,78,76,74,0,71,0,69,74,78,81,86,85,81,78,79,78,74,71,76,74,73,0]
for j in range(16):
    c=chords[j%8]
    for m in c[:4]:mix(score,3*j,tone(m,4.7,1)*.19)
    for k,id in enumerate([0,2,3,1,4,2]):
        mix(score,j*3+.5*k,tone(c[id]+12,2.4)*(.45 if k%3 else .64))
    for k,m in enumerate(song[2*j:2*j+2]):
        if m:mix(score,j*3+1.5*k,tone(m,3.2,1)*.48)
    if j%4==2:
        for k,m in enumerate([81,86,90]):mix(score,j*3+1.93+.26*k,tone(m,2.6)*.21)
save('grove',score+.21*np.roll(score,12000)+.11*np.roll(score,24000))
def wind(n,hz):return sosfilt(butter(3,hz,fs=sr,output='sos'),rng.normal(size=n))
a=t(18)
amb=wind(len(a),560)*(.22+.06*np.sin(2*np.pi*a/9))
for i in [2,2.3,5,11,11.29,14]:
    b=t(.24)
    mix(amb,i,.028*np.sin(2*np.pi*b*(1800+4000*b+100*np.cos(29*b)))*np.sin(np.pi*b/.24)**3)
save('wind',amb,.28)
for name,notes in dict(win=[69,74,78,81,86,90],gem=[86,93],focus=[74],ok=[71,78],back=[71,64],use=[55,62],spawn=[62,69,74],ice=[88,93,100],death=[66,62,57,50]).items():
    gap=.14 if name in ('win','death') else .063
    secs=1.6 if name in ('win','spawn','gem') else .54
    x=t(secs+gap*len(notes))*0
    for j,m in enumerate(notes): mix(x,j*gap,tone(m,secs))
    save(name,x,.36)
for name,d,f,rate,hz in [('jump',.29,360,860,0),('step',.105,120,-180,1050),('land',.17,179,-370,480),('fire',.57,180,85,1800),('gate',.72,79,-31,390)]:
    a=t(d)
    x=.19*np.sin(2*np.pi*a*(f+a*rate))
    if hz:x+=wind(len(a),hz)
    save(name,x*np.sin(np.pi*a/d)**.8*np.exp(-a*2/d),.18 if name=='step' else .42)
