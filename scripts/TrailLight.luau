-- Trail Light for VISE 1.1.0 / story mode 1.0.2.1
-- T toggles the light. B changes brightness. Y changes mount.
local mount = "SKEL_Head"
local enabled, high = false, false
local owner, bone = nil, nil
local call = vise.native.call
local hit,pos,normal,entity = buffer.create(16),buffer.create(16),buffer.create(16),buffer.create(16)
local probeAvailable,reported = true,false
local function trace(ped,dx,dy,dz)
    local cx,cy,cz = call("CAMERA::GET_GAMEPLAY_CAM_COORD","->v3")
    local reach = high and 40 or 26
    local id = call("SHAPETEST::START_EXPENSIVE_SYNCHRONOUS_SHAPE_TEST_LOS_PROBE",
        "v3,v3,i32,h,i32->i32",cx,cy,cz,cx+dx*reach,cy+dy*reach,cz+dz*reach,-1,ped,4)
    if not id or id == 0 then return end
    local status = call("SHAPETEST::GET_SHAPE_TEST_RESULT","i32,buf,buf,buf,buf,b->i32",
        id,hit,pos,normal,entity,false)
    if status ~= 2 or buffer.readi32(hit,0)==0 then return end
    local a,b,c = buffer.readf32(pos,0),buffer.readf32(pos,4),buffer.readf32(pos,8)
    local t = (a-cx)*dx+(b-cy)*dy+(c-cz)*dz
    if not (t>0.05 and t<reach+0.1) then return end
    local nx,ny,nz = buffer.readf32(normal,0),buffer.readf32(normal,4),buffer.readf32(normal,8)
    local n2 = nx*nx+ny*ny+nz*nz
    if not (n2>0.8 and n2<1.2 and nx*dx+ny*dy+nz*dz<0) then nx,ny,nz=-dx,-dy,-dz end
    return a,b,c,nx,ny,nz
end
local function light(x,y,z,radius,power)
    call("GRAPHICS::DRAW_LIGHT_WITH_RANGE","v3,i32,i32,i32,f32,f32->",
        x,y,z,255,249,232,radius,power*(high and 2.2 or 1))
end
local function illuminate()
    local ped = call("PLAYER::PLAYER_PED_ID","->h")
    if not ped or ped == 0 then return end
    if call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",ped,true,false,false) then return end
    if not call("CAMERA::IS_GAMEPLAY_CAM_RENDERING","->b") then return end
    if ped ~= owner or not bone then
        owner = ped
        bone = call("ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME","h,u32->i32",ped,vise.joaat(mount))
    end
    local px,py,pz = call("ENTITY::GET_ENTITY_COORDS","h,b->v3",ped,true)
    local x,y,z = px,py,pz+0.60
    if bone and bone >= 0 then
        local a,b,c = call("ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE","h,i32->v3",ped,bone)
        if (a-px)^2+(b-py)^2+(c-pz)^2 < 4 then
            x,y,z = a,b,c
        end
    end
    if mount == "SKEL_Head" then z += 0.10 end
    local pitch,_,yaw = call("CAMERA::GET_GAMEPLAY_CAM_ROT","i32->v3",2)
    local dx,dy,dz = -math.sin(yaw)*math.cos(pitch),math.cos(yaw)*math.cos(pitch),math.sin(pitch)
    local ok,a,b,c,nx,ny,nz
    if probeAvailable then
        ok,a,b,c,nx,ny,nz = pcall(trace,ped,dx,dy,dz)
        if not ok then
            probeAvailable=false
            vise.log("Trail Light using distance fallback: "..tostring(a))
        end
    end
    if ok and a then
        local range=math.sqrt((a-x)^2+(b-y)^2+(c-z)^2)
        local size=math.clamp(0.46+range*0.095,0.5,2.6)
        local lift=math.min(size*0.48,math.max(0.11,range*0.42))
        local power=math.min(42,8+size*size*6)
        -- Keep both lights on the visible side of the surface.
        light(a+nx*lift,b+ny*lift,c+nz*lift,size*1.35,power)
        light(a+nx*lift*1.5,b+ny*lift*1.5,c+nz*lift*1.5,size*2.75,power*0.26)
        if not reported then
            vise.log(string.format("Trail Light surface lock %.2f m",range))
            reported=true
        end
    else
        for _,d in ipairs({0.85,2.5,5.3,9.8}) do
            light(x+dx*d,y+dy*d,z+dz*d,0.85+d*0.42,4+d*1.6)
        end
    end
    -- Low spill stays at the chosen mount.
    light(x+dx*0.26,y+dy*0.26,z+dz*0.26,0.74,0.85)
end

vise.on_tick(function()
    if not vise.native.available() then return end
    if vise.input.just_pressed("T") then
        enabled = not enabled; reported = false
        bone = nil
        vise.log(enabled and "Trail Light on" or "Trail Light off")
    end
    if not enabled then return end
    if vise.input.just_pressed("B") then high = not high end
    if vise.input.just_pressed("Y") then
        mount = mount == "SKEL_Head" and "SKEL_R_Hand" or "SKEL_Head"
        bone = nil
        vise.log("Trail Light mount " .. mount)
    end
    local ok,err = pcall(illuminate)
    if not ok then
        enabled = false
        vise.log("Trail Light disabled after native error: " .. tostring(err))
    end
end)
vise.log("Trail Light 2 ready. T on/off, B brightness, Y head/hand.")

