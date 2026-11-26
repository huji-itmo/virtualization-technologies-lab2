#!/usr/bin/env python3
"""Inject keyboard/mouse input into the lab's nested Fedora through QMP."""
import base64
import json
from pathlib import Path
import subprocess
import sys

action = sys.argv[1:]
host_domain = None
if action and action[0] == '--host-domain':
    host_domain = action[1]
    if host_domain not in ('lab2-ubuntu', 'lab2-win10'):
        raise SystemExit('Expected lab2-ubuntu or lab2-win10')
    action = action[2:]
program = r'''
import json,subprocess,time
action=ACTION
base=BASE
def send(events):
    request={'execute':'input-send-event','arguments':{'events':events}}
    result=subprocess.run(base+[json.dumps(request)],check=True,capture_output=True,text=True)
    response=json.loads(result.stdout)
    if 'error' in response:raise RuntimeError(response['error'])
def key(codes):
    send([{'type':'key','data':{'down':True,'key':{'type':'qcode','data':c}}} for c in codes])
    time.sleep(.12)
    send([{'type':'key','data':{'down':False,'key':{'type':'qcode','data':c}}} for c in reversed(codes)])
    time.sleep(.12)
if action[0]=='key':key(action[1].split('+'))
elif action[0]=='type':
    mapping={' ':'spc','-':'minus','=':'equal','/':'slash','.':'dot',',':'comma',chr(39):'apostrophe',';':'semicolon','[':'bracket_left',']':'bracket_right',chr(92):'backslash','`':'grave_accent',chr(10):'ret'}
    shifted={'_':'minus',':':'semicolon','"':'apostrophe','~':'grave_accent','!':'1','@':'2','#':'3','$':'4','%':'5','^':'6','&':'7','*':'8','(':'9',')':'0','+':'equal','{':'bracket_left','}':'bracket_right','<':'comma','>':'dot','?':'slash','|':'backslash'}
    for char in action[1]:
        if char.isupper() and char.isascii():key(['shift',char.lower()])
        elif char in shifted:key(['shift',shifted[char]])
        else:key([mapping.get(char,char)])
elif action[0]=='click':
    x,y,width,height=map(int,action[1:])
    send([{'type':'abs','data':{'axis':'x','value':int(x*32767/(width-1))}},{'type':'abs','data':{'axis':'y','value':int(y*32767/(height-1))}}])
    send([{'type':'btn','data':{'down':True,'button':'left'}}])
    time.sleep(.12)
    send([{'type':'btn','data':{'down':False,'button':'left'}}])
else:raise SystemExit('Expected: key, type, or click')
'''.replace('ACTION', repr(action), 1)
base = (['virsh', '-c', 'qemu:///session', 'qemu-monitor-command', host_domain]
        if host_domain else ['sudo', '-u', 'vboxuser', 'env', 'XDG_RUNTIME_DIR=/run/user/1000',
                             'virsh', '-c', 'qemu:///session', 'qemu-monitor-command', 'fedora-unkno'])
program = program.replace('BASE', repr(base), 1)
if host_domain:
    subprocess.run([sys.executable, '-c', program], check=True)
    raise SystemExit()
encoded = base64.b64encode(program.encode()).decode()
command = f"printf %s {encoded} | base64 -d >/tmp/lab2-input.py; python3 /tmp/lab2-input.py"
subprocess.run([sys.executable, str(Path(__file__).with_name('lab2-guest.py')), command], check=True)
