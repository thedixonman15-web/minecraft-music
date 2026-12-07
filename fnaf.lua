-- Five Nights at Bozo's / CC:Tweaked
local m=peripheral.find('monitor') or term.current()
local s=peripheral.find('speaker')
local C=colors
if m.setTextScale then m.setTextScale(0.5) end
local W,H=m.getSize()
local buttons={}
local function sound(n,v,p) if s then pcall(s.playSound,n,v or 1,p or 1) end end
local function rect(x,y,w,h,c) m.setBackgroundColor(c); for j=math.max(1,y),math.min(H,y+h-1) do local a=math.max(1,x); local b=math.min(W,x+w-1); if b>=a then m.setCursorPos(a,j); m.write(string.rep(' ',b-a+1)) end end end
local function txt(x,y,t,fg,bg) if y<1 or y>H or x>W then return end; x=math.max(1,x); m.setCursorPos(x,y); m.setTextColor(fg or C.white); m.setBackgroundColor(bg or C.black); m.write(t:sub(1,W-x+1)) end
local function center(y,t,fg,bg) txt(math.floor((W-#t)/2)+1,y,t,fg,bg) end
local function btn(x,y,w,t,c,action) rect(x,y,w,2,c); txt(x+math.max(0,math.floor((w-#t)/2)),y,t,C.white,c); buttons[#buttons+1]={x=x,y=y,w=w,a=action} end
local function clear() buttons={}; m.setBackgroundColor(C.black); m.clear() end
local night=1
local f=fs.open('bozo.save','r'); if f then night=math.max(1,math.min(5,tonumber(f.readAll()) or 1)); f.close() end
local state='menu'; local power,elapsed,left,right,cam,lightL,lightR,actors,blackout
local rooms={'STAGE','DINING','LEFT HALL','RIGHT HALL','BACKSTAGE','KITCHEN'}
local function start() power=100; elapsed=0; left=false; right=false; cam=0; lightL=false; lightR=false; blackout=0; actors={{name='BOZO',pos=1,side='L',route={1,2,3,7},step=1,wait=0},{name='GIGGLES',pos=1,side='R',route={1,6,4,8},step=1,wait=0},{name='RUSTY',pos=5,side='L',route={5,2,3,7},step=1,wait=0}}; state='play'; sound('minecraft:block.iron_door.close') end
local function face(x,y,col) rect(x+2,y,2,1,col); rect(x+8,y,2,1,col); rect(x,y+1,12,6,col); rect(x+2,y+2,3,2,C.black); rect(x+7,y+2,3,2,C.black); rect(x+3,y+2,1,1,C.white); rect(x+8,y+2,1,1,C.white); rect(x+3,y+5,6,1,C.black); rect(x+4,y+5,1,1,C.white); rect(x+7,y+5,1,1,C.white) end
local function draw()
 clear()
 if state=='menu' then center(3,'FIVE NIGHTS AT BOZO\'S',C.red); face(math.floor(W/2)-6,6,C.gray); center(15,'NIGHT '..night,C.yellow); btn(math.floor(W/2)-8,H-6,16,'START NIGHT',C.gray,'start'); center(H-2,'Touch START or press ENTER'); return end
 if state=='dead' or state=='win' then if state=='dead' then rect(1,1,W,H,C.red); face(math.floor(W/2)-6,4,C.gray); center(13,'YOU DID NOT SURVIVE',C.white,C.red) else center(6,'6 AM',C.yellow); center(9,'NIGHT COMPLETE!',C.lime) end; btn(math.floor(W/2)-8,H-4,16,'MAIN MENU',C.gray,'menu'); return end
 local hour=math.floor(elapsed/30); txt(2,1,'NIGHT '..night,C.yellow); txt(W-10,1,(hour==0 and '12' or tostring(hour))..' AM'); txt(2,2,'POWER '..math.ceil(power)..'%',power<20 and C.red or C.lime); rect(15,2,math.floor((W-17)*power/100),1,C.green)
 if power<=0 then center(math.floor(H/2),'POWER OUT',C.red); return end
 local bottom=H-5
 if cam>0 then rect(2,4,W-2,H-10,C.gray); for i=1,45 do local x=math.random(2,W-1); local y=math.random(4,H-7); txt(x,y,'.',C.lightGray,C.gray) end; center(4,'CAM '..cam..' / '..rooms[cam],C.white,C.gray); local k=0; for _,a in ipairs(actors) do if a.pos==cam then face(4+k*14,7,C.brown); txt(4+k*14,14,a.name,C.white,C.gray); k=k+1 end end; if k==0 then center(10,'NO MOVEMENT',C.lightGray,C.gray) end
 else
 local d=math.max(6,math.floor(W/6)); rect(2,4,d,H-10,left and C.gray or (lightL and C.lightGray or C.black)); rect(W-d,4,d,H-10,right and C.gray or (lightR and C.lightGray or C.black)); rect(d+3,4,W-2*d-5,H-10,C.gray); rect(d+5,6,W-2*d-9,3,C.black); center(6,'SECURITY OFFICE',C.lightGray); rect(d+3,H-10,W-2*d-5,3,C.brown); center(H-9,'[ FAN ]   [ CCTV ]',C.white,C.brown); for _,a in ipairs(actors) do if a.pos==7 and lightL and not left then face(2,7,C.brown) elseif a.pos==8 and lightR and not right then face(W-12,7,C.brown) end end; txt(2,4,left and 'LOCKED' or 'LEFT',C.white,left and C.gray or C.black); txt(W-d,4,right and 'LOCKED' or 'RIGHT',C.white,right and C.gray or C.black)
 end
 local q=math.floor(W/5); btn(1,bottom,q,'L DOOR',left and C.red or C.gray,'left'); btn(q+1,bottom,q,'L LIGHT',lightL and C.orange or C.gray,'ll'); btn(2*q+1,bottom,q,cam>0 and 'OFFICE' or 'CAMERAS',C.blue,'cam'); btn(3*q+1,bottom,q,'R LIGHT',lightR and C.orange or C.gray,'rl'); btn(4*q+1,bottom,W-4*q,'R DOOR',right and C.red or C.gray,'right'); local z=math.floor(W/6); for i=1,6 do btn((i-1)*z+1,H-2,z,'CAM '..i,cam==i and C.green or C.gray,'c'..i) end
end
local function action(a)
 if a=='menu' then state='menu'; return end
 if state=='menu' and a=='start' then start(); return end
 if state~='play' or power<=0 then return end
 if a=='left' then left=not left; sound('minecraft:block.iron_door.close') elseif a=='right' then right=not right; sound('minecraft:block.iron_door.close') elseif a=='ll' then lightL=not lightL elseif a=='rl' then lightR=not lightR elseif a=='cam' then cam=cam==0 and 1 or 0; sound('minecraft:block.lever.click') elseif a:match('^c%d$') then cam=tonumber(a:sub(2)); sound('minecraft:block.lever.click') end
end
local function die() state='dead'; sound('minecraft:entity.ender_dragon.growl',2,0.8) end
local function tick()
 if state~='play' then return end
 elapsed=elapsed+0.5
 if elapsed>=180 then state='win'; sound('minecraft:ui.toast.challenge_complete'); night=math.min(5,night+1); local f=fs.open('bozo.save','w'); if f then f.write(tostring(night)); f.close() end; return end
 power=math.max(0,power-0.5*(0.22+(left and 0.35 or 0)+(right and 0.35 or 0)+(cam>0 and 0.15 or 0)+(lightL and 0.18 or 0)+(lightR and 0.18 or 0)))
 if power<=0 then blackout=blackout+0.5; if blackout>=8 then die() end; return end
 for i,a in ipairs(actors) do
 if i<3 or night>=2 then
 a.wait=a.wait+0.5
 if a.step==4 then if a.wait>=4 then if (a.side=='L' and left) or (a.side=='R' and right) then a.step=1; a.pos=a.route[1]; a.wait=0; sound('minecraft:block.anvil.land',0.6) else die(); return end end
 elseif a.wait>=math.max(3,12-night) then a.wait=0; if math.random()<0.35+night*0.09 then a.step=a.step+1; a.pos=a.route[a.step]; if a.step==4 then sound('minecraft:block.wooden_door.open',0.8,0.6) end end end
 end end
end
local keymap={[keys.a]='left',[keys.d]='right',[keys.q]='ll',[keys.e]='rl',[keys.space]='cam',[keys.one]='c1',[keys.two]='c2',[keys.three]='c3',[keys.four]='c4',[keys.five]='c5',[keys.six]='c6',[keys.enter]='start',[keys.backspace]='menu'}
if W<39 or H<20 then print('Monitor too small: '..W..'x'..H); return end
local timer=os.startTimer(0.5); draw(); print('FNAF: A/D doors, Q/E lights, SPACE cameras, 1-6 feeds, Enter start, Backspace menu, Ctrl+T quit')
while true do local ev,a,b,c=os.pullEventRaw(); if ev=='terminate' then break elseif ev=='timer' and a==timer then tick(); timer=os.startTimer(0.5); draw() elseif ev=='key' then if keymap[a] then action(keymap[a]); draw() end elseif ev=='monitor_touch' or (ev=='mouse_click' and not m.setTextScale) then for _,v in ipairs(buttons) do if b>=v.x and b<v.x+v.w and c>=v.y and c<v.y+2 then action(v.a); draw(); break end end end end
clear(); m.setCursorPos(1,1); m.setTextColor(C.white)
