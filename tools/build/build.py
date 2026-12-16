"""Cross-platform reproducible export. No Python dependency at game runtime."""
import os, shutil, subprocess, pathlib, sys
root=pathlib.Path(__file__).resolve().parents[2]
os.chdir(root)
out=root/'build/windows'
out.mkdir(parents=True,exist_ok=True)
exe=out/'ElementalDuo.exe'
engine=os.environ.get('GODOT','godot')
def run(*args):
    subprocess.run([engine,'--headless',*args],check=True)
run('--import')
if '--test' in sys.argv:
    for script,extra in [('prototype',[]),('circuits',[]),('routes',[]),('routes',['--all-gems']),('flow',['--test-profile'])]:
        run('--fixed-fps','60','--script','tests/'+script+'.gd','--',*extra)
run('--export-release','Windows Desktop',str(exe))
assert exe.read_bytes()[:2]==b'MZ' and exe.with_suffix('.pck').stat().st_size>100000
for item in ['tools/build/README.txt','tools/build/OpenGL.cmd','docs/TEST_REPORT.md','docs/STEAM_SETUP.md','docs/CONTROLLER_TEST.md']:
    shutil.copy2(item,out)
licenses=['docs/ASSET_LICENSES.md','docs/FONT_LICENSE.txt','docs/GODOT_LICENSE.txt','docs/GODOT_COPYRIGHT.txt']
(out/'LICENSES.txt').write_text('\n\n'.join(pathlib.Path(p).read_text(encoding='utf8') for p in licenses),encoding='utf8')
print("Exported",exe)
