# Temporary Tank Art Pack

These PNG files are placeholder pixel-art assets. Replace them with same-name files to keep scene and script references stable.

## Player Tank

- `tank/player/body.png` - chassis/body shell
- `tank/player/turret.png` - turret body only
- `tank/player/main_cannon.png` - main barrel
- `tank/player/machine_gun.png` - machine gun barrel
- `tank/player/secondary_launcher.png` - missile launcher box
- `tank/player/road_wheel.png` - road wheel, 24x24
- `tank/player/drive_sprocket.png` - drive sprocket, 36x36
- `tank/player/idler_wheel.png` - idler wheel, 32x32
- `tank/player/return_roller.png` - return roller, 14x14
- `tank/player/track_link.png` - one track link
- `tank/player/armor_plate.png` - hanging armor plate
- `tank/player/chain_link.png` - chain armor link
- `tank/player/exhaust_pipe.png` - exhaust pipe

## Enemy Tanks

- `tank/enemy/light_body.png`
- `tank/enemy/medium_body.png`
- `tank/enemy/heavy_body.png`
- `tank/enemy/enemy_turret.png`
- `tank/enemy/enemy_wheel.png`

## Effects

- `effects/shell.png`
- `effects/bullet.png`
- `effects/missile.png`
- `effects/muzzle_flash.png`
- `effects/smoke_puff.png`
- `effects/dust_puff.png`
- `effects/gravel_chip.png`

## Level

- `level/concrete_block.png`
- `level/bunker_block.png`
- `level/bridge_plank.png`
- `level/sign.png`
- `level/flag.png`
- `level/ground_tile.png`
- `level/skyline_ruin.png`

## Replacement Notes

- Keep transparent PNG format.
- Keep the main subject centered in the image.
- Turret and cannon should remain separate images so recoil, aiming, and stabilizer systems still work.
- Wheel images should keep the same canvas size unless you also adjust wheel radius in the tank scripts.
- In Godot import settings, use nearest/disabled filtering for crisp pixel art.
