local weaver={}
function weaver.update(e,dt,c)
    local late=e.hp/e.maxHp<0.4
    e.teleportCooldown=math.max(0,(e.teleportCooldown or 0)-dt)
    if (e.damageTaken or 0)>=e.maxHp*(late and 0.10 or 0.15) and e.teleportCooldown==0 then
        if c.escape(e) then
            e.damageTaken=0
            e.teleportCooldown=2.5
        end
    end
    e.timer=e.timer-dt
    if e.timer>0 then return end
    e.timer=late and 1.5 or 2.2
    e.pattern=(e.pattern or 0)%3+1
    local delay=late and 0.8 or 1
    local p=c.player
    if e.pattern==1 then
        c.rune(p.x,p.y,48,delay)
    elseif e.pattern==2 then
        c.rune(p.x,p.y,43,delay)
        for i=2,late and 6 or 4 do
            local x,y=c.point()
            if x then c.rune(x,y,43,delay) end
        end
    else
        local dx,dy=p.x-e.x,p.y-e.y
        local length=math.max(1,math.sqrt(dx*dx+dy*dy))
        for i=1,5 do
            local d=math.min(length+45,i*length/4)
            c.rune(e.x+dx/length*d,e.y+dy/length*d,35,delay+(i-1)*0.22)
        end
    end
end
return weaver
