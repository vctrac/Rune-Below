local aoe = {}
function aoe.add(zones,x,y,radius,delay)
    zones[#zones+1]={x=x,y=y,radius=radius,remaining=delay,duration=delay}
end
function aoe.update(zones,dt,detonate)
    for i=#zones,1,-1 do
        local z=zones[i]
        z.remaining=z.remaining-dt
        if z.remaining<=0 then table.remove(zones,i); detonate(z) end
    end
end
return aoe
