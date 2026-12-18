if SERVER then
    AddCSLuaFile()
end

SWEP.PrintName = "RedPistol"
SWEP.Instructions = "a cool pistol. First iteration of the addon."
SWEP.Category = "Other"

SWEP.Primary = SWEP.Primary or {}
SWEP.Secondary = SWEP.Secondary or {}
SWEP.soundreload = "Weapon_Pistol.Reload" -- TODO: Double-check reloading sound effects for any inconsistencies.

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.Base = "weapon_base"
SWEP.ViewModel = "models/weapons/c_pistol.mdl"
SWEP.WorldModel = "models/weapons/w_pistol.mdl"
SWEP.UseHands = true

SWEP.DrawAmmo = true
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = 12
SWEP.Primary.DefaultClip = 12
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "Pistol"
SWEP.Primary.Delay = 0.3

SWEP.Secondary.ClipSize = 6
SWEP.Secondary.DefaultClip = 6
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "Buckshot"
SWEP.Secondary.Delay = 0.3
SWEP.FireLightSize = 250
SWEP.FireLightTime = 0.1
SWEP.FireLightColor = Color(255, 70, 10)

SWEP.AutoSwitchTo = true

function SWEP:FireBullets
    local bullet = {}
bullet.Num = 1
bullet.Src = owner:GetShootPos()
bullet.Dir = owner:GetAimVector(1)
bullet.Spread = Vector(0, 0, 0)
bullet.Tracer = 1
bullet.Force = 12
bullet.Damage = 15
bullet.Ammo = Pistol -- Change later if GMod does not recognise "Pistol" as a designated ammo type.

    if SERVER and IsValid(tr.entity) and not tr.Entity:IsWorld() then
        tr.Entity:Ignite(8, 0)
    end
end
function SWEP:CanPrimaryAttack()
    if self:Clip1() <= 0 then
        self:EmitSound("Weapon_Pistol.Empty")
        return false
    end
    return true
end

function SWEP:PrimaryAttack()
    if not self:CanPrimaryAttack() then
         return
    end

    self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
    self:EmitSound("Weapon_Pistol.Single")
    self:ShootBullet(15, 1, 0.02, Pistol, )
    self:TakePrimaryAmmo(1)
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)

    local owner = self:GetOwner()

    if IsValid(owner) then
        owner:SetAnimation(PLAYER_ATTACK1)
        owner:MuzzleFlash()

        if CLIENT then
         self:CreateFireFlash()
        end
    end
end

function SWEP:CanSecondaryAttack()
    if self:Clip2() <= 0 then
        self:EmitSound("Weapon_Pistol.Empty")
        return false
    end
    return true
end

function SWEP:SecondaryAttack()
    if not self:CanSecondaryAttack() then
        return
    end
        self:SetNextSecondaryFire(CurTime() + self.Secondary.Delay)
        self:EmitSound("Weapon_Shotgun.Single")
        self:ShootBullet(15, 6, 0.1)
        self:TakeSecondaryAmmo(2)
        self:SendWeaponAnim(ACT_VM_SECONDARYATTACK)

        local owner = self:GetOwner()
        if IsValid(owner) then
            owner:ViewPunch(Angle(-1, 0, 0))
            owner:SetAnimation(PLAYER_ATTACK1)
             owner:MuzzleFlash()
            if CLIENT then
                owner:CreateFireFlash()
            end
        end
    end

    function SWEP:Reload()
    if self:DefaultReload(ACT_VM_RELOAD)
    elseif self:Clip2() == 0 and owner then
    self:EmitSound("Weapon_Pistol.Reload")

    --Add reload sfx code here for the secondary firing mode (shotgun) as well.

end

if CLIENT then
    function SWEP:DrawViewModel(vm,  wep, ply) -- Draw the view model with a red tint
        if IsValid(vm) then
            vm:SetColor(Color(249, 29, 29)) -- Red tint
            vm:UseHands(Color(128, 128, 80)) -- Red tint for hands
            vm:DrawModel()
        end
    end

    function SWEP:DrawWorldModel()
        self:SetColor(Color(249, 29, 29)) -- Red tint
        self:SetColor(Color(249, 29, 29)) -- Red tint
        self:DrawModel()
    end

    function SWEP:CreateFireFlash()
        if IsValid(self) and not self:IsValid() then return end
        local owner = self:GetOwner()
        if not IsValid(owner) then return end
        if IsValid(self.owner) then
            local viewModel = owner:GetViewModel()
            if not IsValid(viewModel) then return end

            local attachmentNumber = viewModel:LookupAttachment("muzzle")
            if attachmentNumber == 0 then return end

            local attachment = viewModel:GetAttachment(attachmentNumber)
            if not attachment then return end

            local light = DynamicLight(self:EntIndex())
            if light then
                light.pos = attachment.Pos
                light.r = 255
                light.g = 70
                light.b = 10
                light.brightness = 5
                light.Decay = 1000
                light.Size = self.FireLightSize
                light.DieTime = CurTime() + self.FireLightTime
            end
        end
    end
end
