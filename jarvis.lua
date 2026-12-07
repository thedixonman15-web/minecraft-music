-- JARVIS for CC:Tweaked
local m=peripheral.find('monitor') or term.current()
if m.setTextScale then m.setTextScale(0.5) end
local W,H=m.getSize()
local speaker=peripheral.find('speaker')
local page='HOME'; local buttons={}; local logs={}; local running=true
local sides={'left','right','top','bottom','front','back'}
local cfg={name='John',range=32,auto=false,music='https://raw.githubusercontent.com/thedixonman15-web/minecraft-music/main/Ascensionism%20%281%29.dfpwm'}
local function note(s) table.insert(logs,1,tostring(s)); if #logs>40 then table.remove(logs) end end
local function beep(n) if speaker then pcall(speaker.playNote,'pling',1,n or 12) end end
local function call(p,f,...) if p and type(p[f])=='function' then local ok,v=pcall(p[f],...); if ok then return v end end end
local function put(x,y,s,c,b) if y<1 or y>H or x>W then return end; x=math.max(1,x); m.setCursorPos(x,y); m.setTextColor(c or colors.cyan); m.setBackgroundColor(b or colors.black); m.write(tostring(s):sub(1,W-x+1)) end
local function center(y,s,c) put(math.max(1,math.floor((W-#s)/2)+1),y,s,c) end
local function button(x,y,s,fn) put(x,y,s,colors.white,colors.blue); buttons[#buttons+1]={x=x,y=y,w=#s,fn=fn} end
local function go(p) page=p; beep() end
local function scan() local a={} for _,n in ipairs(peripheral.getNames()) do a[#a+1]={name=n,type=peripheral.getType(n),p=peripheral.wrap(n)} end return a end
local function players() local p=peripheral.find('playerDetector'); return call(p,'getPlayersInRange',cfg.range) or {} end
local seen={}; local first=true
local function monitorPlayers() local now={} for _,n in ipairs(players()) do now[n]=true; if not seen[n] and not first then note('Arrival: '..n); beep(18) end end; for n in pairs(seen) do if not now[n] then note('Departure: '..n) end end; seen=now; first=false end
local music=false; local musicRequest=false; local musicError=nil
local function draw()
 W,H=m.getSize(); buttons={}; m.setBackgroundColor(colors.black); m.clear(); center(1,'J.A.R.V.I.S.  //  BASE OS',colors.cyan); center(2,textutils.formatTime(os.time(),true)..'  |  '..page,colors.lightGray)
 local x=1; local y=4; for _,p in ipairs({'HOME','POWER','PLAYERS','DEVICES','CONTROL','LOG','MEDIA'}) do local s=' '..p..' '; if x+#s>W then x=1;y=y+1 end; button(x,y,s,function() go(p) end); x=x+#s+1 end
 local start=y+2; local function line(s,c) if start<H-2 then put(2,start,s,c); start=start+1 end end
 if page=='HOME' then
 center(start,'WELCOME BACK, '..cfg.name:upper(),colors.white); start=start+2
 center(start,'[ ((  O  )) ]',colors.lightBlue); start=start+2
 line('SYSTEM STATUS: ONLINE',colors.lime); line('Connected peripherals: '..#scan()); line('Nearby players: '..#players()); line('Speaker: '..(speaker and 'ONLINE' or 'NOT FOUND')); line('Player detector: '..(peripheral.find('playerDetector') and 'ONLINE' or 'NOT FOUND')); line('Select a module above.');
 elseif page=='POWER' then
 local count=0; for _,d in ipairs(scan()) do local e=call(d.p,'getEnergy'); local cap=call(d.p,'getEnergyCapacity') or call(d.p,'getMaxEnergy'); if type(e)=='number' then count=count+1; line(d.name,colors.white); line(string.format('Stored: %.0f%s',e,type(cap)=='number' and string.format(' / %.0f',cap) or '')); if type(cap)=='number' and cap>0 then local n=math.max(0,math.min(20,math.floor(e/cap*20))); line(string.rep('#',n)..string.rep('-',20-n),colors.lime) end end end; if count==0 then line('No compatible energy peripheral detected.',colors.orange) end
 elseif page=='PLAYERS' then line('Detection radius: '..cfg.range..' blocks'); if not peripheral.find('playerDetector') then line('Connect an Advanced Peripherals Player Detector.',colors.orange) else for _,n in ipairs(players()) do line('DETECTED: '..n,colors.lime) end end
 elseif page=='DEVICES' then for _,d in ipairs(scan()) do line(d.name..' : '..tostring(d.type),colors.white) end
 elseif page=='CONTROL' then line('Manual redstone outputs (connect devices first).',colors.orange); for _,s in ipairs(sides) do if start<H-2 then local side=s; put(2,start,side..' : '..(redstone.getOutput(side) and 'ON' or 'OFF')); button(22,start,' TOGGLE ',function() local v=not redstone.getOutput(side); redstone.setOutput(side,v); note(side..' output '..tostring(v)); beep() end); start=start+1 end end
 elseif page=='LOG' then for _,s in ipairs(logs) do line(s,colors.lightGray) end
 elseif page=='MEDIA' then line(music and 'Music playing' or 'Music stopped'); if musicError then line(musicError,colors.orange) end; button(2,start,' PLAY ',function() if not music then musicRequest=true; musicError=nil end end); button(12,start,' STOP ',function() music=false; musicRequest=false; if speaker then speaker.stop() end end)
 end
 put(1,H-1,'COMMANDS: type help on computer',colors.gray); button(math.max(1,W-7),H,' EXIT ',function() running=false; os.queueEvent('jarvis_exit') end)
end
local function ui() local timer=os.startTimer(1); draw(); while running do local e,a,b,c=os.pullEvent(); if e=='monitor_touch' then for _,v in ipairs(buttons) do if c==v.y and b>=v.x and b<v.x+v.w then v.fn(); break end end; draw() elseif e=='timer' and a==timer then monitorPlayers(); draw(); timer=os.startTimer(1) elseif e=='jarvis_exit' then return end end end
local function commands() term.clear(); term.setCursorPos(1,1); print('JARVIS command console. Type help.'); while running do write('> '); local s=read(); local cmd,arg=s:match('^(%S+)%s*(.*)$'); cmd=(cmd or ''):lower(); if cmd=='help' then print('home, power, players, devices, control, log, media, on SIDE, off SIDE, play, stop, status, exit') elseif cmd=='exit' then running=false; os.queueEvent('jarvis_exit'); return elseif cmd=='on' or cmd=='off' then local valid=false; for _,v in ipairs(sides) do if arg==v then valid=true end end; if valid then redstone.setOutput(arg,cmd=='on'); note(s); print('Output updated') else print('Invalid side') end elseif cmd=='play' then if not music then musicRequest=true; musicError=nil end elseif cmd=='stop' then music=false; musicRequest=false; if speaker then speaker.stop() end elseif cmd=='status' then print('Online. '..#scan()..' peripherals. '..#players()..' nearby players.') elseif ({home=true,power=true,players=true,devices=true,control=true,log=true,media=true})[cmd] then go(cmd:upper()) else print('Unknown command. Type help.') end end end
local function audio() local decoderModule=require('cc.audio.dfpwm'); while running do if musicRequest then musicRequest=false; if not speaker then musicError='No speaker connected' else music=true; local ok,err=pcall(function() local r,msg=http.get(cfg.music,nil,true); if not r then error(msg or 'Download failed') end; local decode=decoderModule.make_decoder(); while music and running do local chunk=r.read(6000); if not chunk then break end; local samples=decode(chunk); while music and not speaker.playAudio(samples) do os.pullEvent('speaker_audio_empty') end end; r.close() end); music=false; if not ok then musicError=tostring(err); note(musicError) end end end; sleep(0.2) end end
note('System boot complete'); beep(12)
local ok,err=pcall(function() parallel.waitForAny(ui,commands,audio) end)
if speaker then speaker.stop() end
m.setBackgroundColor(colors.black); m.clear(); m.setCursorPos(1,1); m.setTextColor(colors.white); m.write('JARVIS offline'); if not ok then print(err) end
