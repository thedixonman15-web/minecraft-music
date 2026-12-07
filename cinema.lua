local base='https://raw.githubusercontent.com/thedixonman15-web/minecraft-music/main/'
local m=assert(peripheral.find('monitor'),'No monitor')
local s=assert(peripheral.find('speaker'),'No speaker')
local decode=require('cc.audio.dfpwm').make_decoder()
m.setTextScale(0.5)
local w,h=m.getSize()
local W,H=64,24
if w<W or h<H then error('Monitor too small: '..w..'x'..h..' characters') end
local v=assert(http.get(base..'clip.ccv',nil,true))
local a=assert(http.get(base..'clip.dfpwm',nil,true))
local hex='0123456789abcdef'
local function readn(handle,n)
 local t={} local got=0
 while got<n do local p=handle.read(n-got) if not p then break end t[#t+1]=p got=got+#p end
 if got==0 then return nil end
 return table.concat(t)
end
m.setBackgroundColor(colors.black) m.clear()
local start=os.epoch('utc')
local function video()
 local frame=0
 while true do
  local p=readn(v,48+W*H*3)
  if not p or #p<48+W*H*3 then break end
  local delay=frame/10-(os.epoch('utc')-start)/1000
  if delay>0 then sleep(delay) end
  for i=0,15 do local r,g,b=p:byte(i*3+1,i*3+3) m.setPaletteColor(2^i,r/255,g/255,b/255) end
  for y=0,H-1 do
   local t,f,b={},{},{}
   for x=0,W-1 do local c,fg,bg=p:byte(49+(y*W+x)*3,51+(y*W+x)*3) t[x+1]=string.char(c) f[x+1]=hex:sub(fg+1,fg+1) b[x+1]=hex:sub(bg+1,bg+1) end
   m.setCursorPos(math.floor((w-W)/2)+1,math.floor((h-H)/2)+y+1) m.blit(table.concat(t),table.concat(f),table.concat(b))
  end
  frame=frame+1
  sleep(0)
 end
end
local function audio()
 while true do local p=readn(a,6000) if not p then break end local samples=decode(p) while not s.playAudio(samples) do os.pullEvent('speaker_audio_empty') end end
end
local ok,err=pcall(function() parallel.waitForAll(video,audio) end)
v.close() a.close()
if not ok then s.stop() error(err,0) end
