local m=peripheral.find('monitor') or error('Connect an Advanced Monitor')
local sp=peripheral.find('speaker')
m.setTextScale(0.5)
local w,h=m.getSize()
local C=colors
local db={}; local file='casino_accounts'
if fs.exists(file) then local f=fs.open(file,'r'); db=textutils.unserialize(f.readAll()) or {}; f.close() end
local function save() local f=fs.open(file,'w'); f.write(textutils.serialize(db)); f.close() end
local user=''; local bet=10; local buttons={}; local page='menu'; local msg=''; local busy=false
local function line(y,s,c,b,x) m.setBackgroundColor(b or C.black); m.setTextColor(c or C.white); m.setCursorPos(x or math.max(1,math.floor((w-#s)/2)+1),y); m.write(s:sub(1,w-(x or math.max(1,math.floor((w-#s)/2)+1))+1)) end
local function button(y,s,fn,x,width) x=x or 2; width=width or w-2; m.setBackgroundColor(C.gray); m.setCursorPos(x,y); m.write(string.rep(' ',width)); line(y,s,C.white,C.gray,x+math.max(0,math.floor((width-#s)/2))); buttons[#buttons+1]={x,x+width-1,y,fn} end
local function sound(win) if sp then pcall(sp.playSound,win and 'minecraft:entity.player.levelup' or 'minecraft:block.note_block.bass',0.7,1) end end
local function balance() return db[user] or 0 end
local function settle(payout,description) db[user]=balance()+payout; save(); msg=description..' | Return: '..payout; sound(payout>bet); busy=false end
local function stake() if busy then return false end; if balance()<bet then msg='Not enough chips'; return false end; db[user]=balance()-bet; save(); busy=true; return true end
local function spin() for i=1,5 do line(12,'   '..math.random(0,99)..'  '..math.random(0,99)..'  '..math.random(0,99)..'   ',C.yellow); sleep(.12) end end
local function roll(n) return math.random(1,n) end
local function play(kind,choice)
 if not stake() then return end; spin(); local p=0; local s=''
 if kind=='roulette' then local n=math.random(0,36); local reds={[1]=true,[3]=true,[5]=true,[7]=true,[9]=true,[12]=true,[14]=true,[16]=true,[18]=true,[19]=true,[21]=true,[23]=true,[25]=true,[27]=true,[30]=true,[32]=true,[34]=true,[36]=true}; local color=n==0 and 'GREEN' or (reds[n] and 'RED' or 'BLACK'); s=n..' '..color; if choice==color then p=2*bet elseif choice=='ZERO' and n==0 then p=36*bet end
 elseif kind=='dice' then local a,b=roll(6),roll(6); local n=a+b; s=a..' + '..b..' = '..n; if choice=='SEVEN' and n==7 then p=5*bet elseif choice=='LOW' and n<7 or choice=='HIGH' and n>7 then p=2*bet end
 elseif kind=='slots' then local a,b,c=roll(6),roll(6),roll(6); s=a..' | '..b..' | '..c; if a==b and b==c then p=(a==6 and 60 or 24)*bet elseif a==b or b==c or a==c then p=bet end
 elseif kind=='coin' then local n=roll(2)==1 and 'HEADS' or 'TAILS'; s=n; if choice==n then p=math.floor(bet*1.95) end
 elseif kind=='keno' then local drawn={}; while #drawn<5 do local n=roll(20); local found=false; for _,v in ipairs(drawn) do if v==n then found=true end end; if not found then drawn[#drawn+1]=n end end; s=table.concat(drawn,', '); for _,n in ipairs(drawn) do if n==choice then p=math.floor(bet*3.8) end end
 elseif kind=='wheel' then local n=roll(20); local mult=n<=10 and 0 or n<=16 and 1 or n<=19 and 2 or 6; p=bet*mult; s='Wheel landed on x'..mult
 end; settle(p,s)
end
local deck,hand,dealer
local function card() if #deck==0 then error('Empty deck') end; return table.remove(deck,roll(#deck)) end
local function score(a) local n,aces=0,0; for _,v in ipairs(a) do n=n+math.min(v,10); if v==1 then aces=aces+1 end end; while aces>0 and n<=11 do n=n+10; aces=aces-1 end; return n end
local function cards(a) local t={}; for _,v in ipairs(a) do t[#t+1]=({[1]='A',[11]='J',[12]='Q',[13]='K'})[v] or tostring(v) end; return table.concat(t,' ') end
local function stand() while score(dealer)<17 do dealer[#dealer+1]=card() end; local a,b=score(hand),score(dealer); local p=0; if a<=21 then if b>21 or a>b then p=2*bet elseif a==b then p=bet end end; settle(p,'You '..a..' / Dealer '..b..' ('..cards(dealer)..')') end
local function blackjack() if not stake() then return end; deck={}; for i=1,13 do for j=1,4 do deck[#deck+1]=i end end; hand={card(),card()}; dealer={card(),card()}; if score(hand)==21 or score(dealer)==21 then local p=score(hand)==21 and (score(dealer)==21 and bet or math.floor(2.5*bet)) or 0; settle(p,'You '..score(hand)..' / Dealer '..score(dealer)) end end
local function login() term.clear(); term.setCursorPos(1,1); print('Choose a local casino account (not authenticated):'); local n=read(); if n:match('^[%w_%-]+$') then user=n; if not db[n] then db[n]=1000; save() end; msg='Welcome '..n end end
login()
local function draw()
 buttons={}; m.setBackgroundColor(C.black); m.clear(); line(1,'B O Z O   C A S I N O',C.yellow); line(2,user..' | CHIPS '..balance()..' | BET '..bet,C.lime); line(h-2,msg,C.yellow)
 if page=='menu' then local games={{'EUROPEAN ROULETTE','roulette'},{'BLACKJACK','blackjack'},{'DICE','dice'},{'SLOTS','slots'},{'COIN FLIP','coin'},{'KENO','keno'},{'PRIZE WHEEL','wheel'},{'LEADERBOARD','leader'}}; for i,g in ipairs(games) do local name,id=g[1],g[2]; button(i+3,name,function() page=id; msg='' end) end; button(13,'SWITCH ACCOUNT (computer keyboard)',login)
 elseif page=='leader' then local a={}; for n,v in pairs(db) do a[#a+1]={n,v} end; table.sort(a,function(x,y) return x[2]>y[2] end); for i=1,math.min(#a,h-7) do line(i+3,i..'. '..a[i][1]..' : '..a[i][2]) end
 elseif page=='blackjack' then line(4,'Dealer stands on all 17 | Blackjack pays 3:2'); if busy then line(6,'Dealer: '..cards({dealer[1]})..' ?'); line(8,'Your hand: '..cards(hand)..' = '..score(hand)); button(10,'HIT',function() hand[#hand+1]=card(); if score(hand)>21 then settle(0,'BUST: '..score(hand)) elseif score(hand)==21 then stand() end end); button(11,'STAND',stand) else button(7,'DEAL',blackjack) end
 else local choices={roulette={'RED','BLACK','ZERO'},dice={'LOW','HIGH','SEVEN'},slots={'SPIN'},coin={'HEADS','TAILS'},wheel={'SPIN'}}; local odds={roulette='Single zero | 2.70% house edge',dice='Low 2-6 / High 8-12 / Seven pays 4:1',slots='3 matching: x24 or x60 | Pair: x1',coin='50/50 | Return x1.95',keno='Pick one number | 5 of 20 drawn | x3.8',wheel='20 equal sectors | 0, 1, 2, 6x'}; line(4,page:upper(),C.cyan); line(5,odds[page] or ''); if page=='keno' then local bw=math.floor((w-2)/5); for i=1,20 do local n=i; button(7+math.floor((i-1)/5),tostring(i),function() play('keno',n) end,2+((i-1)%5)*bw,bw-1) end else for i,v in ipairs(choices[page] or {}) do local choice=v; button(i+6,v,function() play(page,choice) end) end end end
 if not busy then local bw=math.floor((w-2)/3); button(h-1,'BET -',function() bet=math.max(10,bet-10) end,2,bw); button(h-1,'BET +',function() bet=math.min(10000,bet+10) end,2+bw,bw); button(h-1,'LOBBY',function() page='menu'; msg='' end,2+2*bw,bw) end
end
while true do draw(); local e,side,x,y=os.pullEvent('monitor_touch'); if side==peripheral.getName(m) then for _,b in ipairs(buttons) do if x>=b[1] and x<=b[2] and y==b[3] then b[4](); break end end end end
