#!/usr/bin/env python3
"""Independent local BSON/OP_MSG SCRAM synthetic peer, never external."""
import base64, hashlib, hmac, os, pathlib, secrets, socket, struct, subprocess, tempfile, threading, time
ROOT=pathlib.Path(__file__).resolve().parents[2] if len(pathlib.Path(__file__).resolve().parents)>2 else pathlib.Path.cwd()
COMPILER=os.environ.get('WANG_GATE_COMPILER','wang')
CRYPTO=pathlib.Path(os.environ.get('WANG_CRYPTO_ROOT',str(ROOT.parent/'wang/libraries/wang-crypto')))
PIN='f9fe28aed3b157b57e6e6f276bd0d49af4ed2f2f'
MODES=('fragment','third_round','wrong_nonce','wrong_proof','wrong_conversation','duplicate','timeout','bad_bson','bad_correlation')
def cstring(s): return s.encode()+b'\0'
def doc(pairs):
    out=bytearray()
    for key,value in pairs:
        if isinstance(value,bool): kind=8; raw=bytes([value])
        elif isinstance(value,int): kind=16; raw=struct.pack('<i',value)
        elif isinstance(value,float): kind=1; raw=struct.pack('<d',value)
        elif isinstance(value,bytes): kind=5; raw=struct.pack('<iB',len(value),0)+value
        elif isinstance(value,str): kind=2; raw=struct.pack('<i',len(value.encode())+1)+cstring(value)
        elif isinstance(value,list): kind=3; raw=doc(value)
        else: raise ValueError('fixture type')
        out.extend(bytes([kind])+cstring(key)+raw)
    return struct.pack('<i',len(out)+5)+out+b'\0'
def decode(raw):
    assert len(raw)>=5 and struct.unpack_from('<i',raw)[0]==len(raw) and raw[-1]==0
    pos=4; result={}
    while pos<len(raw)-1:
        kind=raw[pos];pos+=1;end=raw.index(0,pos);key=raw[pos:end].decode();pos=end+1;assert key not in result
        if kind==16:value=struct.unpack_from('<i',raw,pos)[0];pos+=4
        elif kind==8:value=bool(raw[pos]);assert raw[pos] in (0,1);pos+=1
        elif kind==2:
            n=struct.unpack_from('<i',raw,pos)[0];pos+=4;assert n>=1 and raw[pos+n-1]==0;value=raw[pos:pos+n-1].decode();pos+=n
        elif kind==5:
            n,sub=struct.unpack_from('<iB',raw,pos);pos+=5;assert n>=0 and sub==0;value=raw[pos:pos+n];pos+=n
        elif kind==3:
            n=struct.unpack_from('<i',raw,pos)[0];value=decode(raw[pos:pos+n]);pos+=n
        else: raise ValueError('unexpected command type')
        result[key]=value
    assert pos==len(raw)-1;return result
def recv_exact(conn,n):
    out=bytearray()
    while len(out)<n:
        part=conn.recv(n-len(out));assert part,'unexpected EOF';out.extend(part)
    return bytes(out)
def incoming(conn):
    head=recv_exact(conn,16);n,req,to,op=struct.unpack('<iiii',head);assert 26<=n<=1048576 and to==0 and op==2013
    body=recv_exact(conn,n-16);assert body[:5]==b'\0'*5;return req,decode(body[5:])
def reply(conn,req,pairs=None,raw=None,fragment=False):
    body=b'\0'*5+(raw if raw is not None else doc(pairs));frame=struct.pack('<iiii',16+len(body),23,req,2013)+body
    if fragment:
        for i in range(0,len(frame),7):conn.sendall(frame[i:i+7]);time.sleep(.001)
    else:conn.sendall(frame)
def peer(listener,mode,nonce,errors):
    try:
        listener.settimeout(3)
        with listener.accept()[0] as conn:
            conn.settimeout(3)
            req,cmd=incoming(conn);assert cmd=={'hello':1,'$db':'admin'}
            reply(conn,req,[('ok',1.0),('maxWireVersion',21),('isWritablePrimary',True)],fragment=mode=='fragment')
            req,cmd=incoming(conn);assert cmd=={'saslStart':1,'mechanism':'SCRAM-SHA-256','payload':f'n,,n=fixture,r={nonce}'.encode(),'options':{'skipEmptyExchange':True},'$db':'auth'}
            remote=(nonce if mode!='wrong_nonce' else 'wrong-prefix')+'-peer';salt=b'fixture-salt-123';first=f'r={remote},s={base64.b64encode(salt).decode()},i=4096'
            fields=[('conversationId',7),('done',False),('payload',first.encode()),('ok',1.0)]
            if mode=='duplicate':fields.insert(1,('conversationId',7))
            reply(conn,req,fields,fragment=mode=='fragment')
            if mode in ('wrong_nonce','duplicate'):assert conn.recv(1)==b'';return
            req,cmd=incoming(conn);assert cmd['saslContinue']==1 and cmd['conversationId']==7 and cmd['$db']=='auth'
            without=f'c=biws,r={remote}';auth=f'n=fixture,r={nonce},{first},{without}'.encode()
            salted=hashlib.pbkdf2_hmac('sha256',b'mock-secret',salt,4096);key=hmac.digest(salted,b'Client Key','sha256');stored=hashlib.sha256(key).digest();sig=hmac.digest(stored,auth,'sha256');proof=base64.b64encode(bytes(a^b for a,b in zip(key,sig))).decode()
            assert cmd['payload']==f'{without},p={proof}'.encode()
            expected=base64.b64encode(hmac.digest(hmac.digest(salted,b'Server Key','sha256'),auth,'sha256')).decode()
            if mode=='wrong_proof':expected=('A' if expected[0]!='A' else 'B')+expected[1:]
            reply(conn,req,[('conversationId',8 if mode=='wrong_conversation' else 7),('done',mode!='third_round'),('payload',f'v={expected}'.encode()),('ok',1.0)],fragment=mode=='fragment')
            if mode in ('wrong_proof','wrong_conversation'):assert conn.recv(1)==b'';return
            if mode=='third_round':
                req,cmd=incoming(conn);assert cmd=={'saslContinue':1,'conversationId':7,'payload':b'','$db':'auth'}
                reply(conn,req,[('conversationId',7),('done',True),('payload',b''),('ok',1.0)])
            req,cmd=incoming(conn);assert cmd=={'ping':1,'$db':'db'}
            if mode=='timeout':time.sleep(.65)
            elif mode=='bad_bson':reply(conn,req,raw=bytes.fromhex('090000000878000200'))
            elif mode=='bad_correlation':reply(conn,req+1,[('ok',1.0)])
            else:reply(conn,req,[('ok',1.0)],fragment=mode=='fragment')
            try: trailing=conn.recv(1)
            except ConnectionResetError:
                # A wrong response correlation is rejected from its header,
                # so unread response tail can cause an expected TCP reset.
                assert mode=='bad_correlation';trailing=b''
            assert trailing==b'', 'unexpected replay or follow-up'
    except BaseException as exc:errors.append(exc)
def run_modes(lane,program):
    selected=os.environ.get('WANG_MOCK_MODE')
    assert selected is None or selected in MODES
    for mode in (MODES if selected is None else (selected,)):
        errors=[];nonce=secrets.token_hex(24)
        with socket.socket() as listener:
            listener.bind(('127.0.0.1',0));listener.listen(1);port=listener.getsockname()[1]
            thread=threading.Thread(target=peer,args=(listener,mode,nonce,errors),daemon=True);thread.start()
            subprocess.run(program+[f'127.0.0.1:{port}',mode,nonce],check=True,timeout=10)
            thread.join(4);assert not thread.is_alive();assert not errors,repr(errors)
        print(f'{lane} {mode}: PASS')
existing=os.environ.get('WANG_MOCK_NATIVE')
if existing:
    # Existing exact static artifact (e.g. stock Linux native); no compiler,
    # dependency discovery, host C toolchain or source rebuild in this lane.
    run_modes('existing-native',[existing])
else:
    with tempfile.TemporaryDirectory(prefix='wang-mongo-scram-mock.') as td:
        tmp=pathlib.Path(td)
        (tmp/'Mongo.wang').write_bytes((ROOT/'src/Lib.wang').read_bytes())
        (tmp/'Scram.wang').write_bytes(subprocess.check_output(['git','-C',str(CRYPTO),'show',f'{PIN}:scram/src/Lib.wang']))
        (tmp/'Client.wang').write_text((ROOT/'scram/src/Lib.wang').read_text().replace('import Mongo;','import "Mongo.wang" as Mongo;').replace('import Scram;','import "Scram.wang" as Scram;'))
        (tmp/'Main.wang').write_text((ROOT/'scram/tests/MockGate.wang').read_text().replace('import MongoScram;','import "Client.wang" as MongoScram;'))
        subprocess.run([COMPILER,'check',str(tmp/'Main.wang'),'--ownership'],check=True,timeout=30)
        subprocess.run([COMPILER,'build-bin',str(tmp/'Main.wang'),'--no-plugins','-o',str(tmp/'native')],check=True,timeout=60)
        for lane,program in [('vm',[COMPILER,'run',str(tmp/'Main.wang'),'--']),('native',[str(tmp/'native/Main')])]:
            run_modes(lane,program)
