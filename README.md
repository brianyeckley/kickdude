# 🤘 KICKDUDE! 🤘

![Kickdude Key Art](assets/images/kickdude_key_art.png)

## ⚡ WELCOME TO THE ARENA, BRO!

Listen up, dude! **Kickdude!** is the most face-melting, bone-shattering, 3D isometric arcade action game ever forged in the legendary fires of the **Godot 4.6 Engine**!

If you ain't kicking dudes, what are you even doing with your life?! Adjust your cowboy hat, shrug on your worn denim jacket, and get ready to boot incoming bad guys straight into orbit with your massive knee-high boots! 

---

## 🎮 HOW TO KICK DUDES (CONTROLS)

It's simple, bro. You see a dude, you boot 'em. Use your keyboard to aim your face-destroying soles:

* **BOOT UP**: `W` or `Up Arrow` ⬆️
* **BOOT DOWN**: `S` or `Down Arrow` ⬇️
* **BOOT LEFT**: `A` or `Left Arrow` ⬅️
* **BOOT RIGHT**: `D` or `Right Arrow` ➡️

**THE GOAL**: Dudes are coming for you, and they're getting faster and angrier. Kick 'em out of the arena to build your ultimate combo, rack up high scores, and prove you're the baddest dude on the block!

---

## 🔥 RADICAL FEATURES

- **GNARLY RAGDOLL PHYSICS**: Watch kicked dudes spin out of control, flail their limbs like crazy, and defy gravity before blasting off screen!
- **DYNAMIC ANIMATIONS**: Procedural leg extensions and hip-sliding motion make every single kick feel like an absolute truck hitting a wall.
- **EPIC GEAR UPGRADES**: Real-time generated superhero capes and scarfs that react dynamically to your movement speed. Look cool while wrecking fools!
- **ARCADE LEADERBOARD**: Local save system to immortalize your name in the Hall of Kick. Show your bros who the true Kickdude is!

---

## 🤠 THE SWAG SHOP (COSMETIC UNLOCKS)

Score big to unlock these sweet, legendary cosmetics and stunt on those ordinary dudes:

| Swag Type | ID | Name | Score Required to Look Rad |
| :--- | :--- | :--- | :--- |
| **HATS** | `none` | Bare Headed | 0 |
| | `cowboy` | Cowboy Hat 🤠 *(Yeehaw, bro!)* | 10 |
| | `viking` | Viking Helmet 🪓 *(Raid the arena!)* | 25 |
| | `chef` | Chef Hat 👨‍🍳 *(Let 'em cook!)* | 50 |
| **OUTFITS** | `none` | Birthday Suit (almost) | 0 |
| | `cape` | Superhero Cape 🦸 *(Catch some air!)* | 15 |
| | `ninja` | Ninja Suit 🥷 *(Sneaky kicks!)* | 35 |
| | `suit` | Dapper Tuxedo 🤵 *(Classy destruction)* | 60 |
| **SHOES** | `none` | Barefoot (Ouch!) | 0 |
| | `spikes` | Spiked Cleats 👟 *(Extra grip!)* | 20 |
| | `golden` | Golden Boots 🪙 *(Bling bling!)* | 40 |
| | `rocket` | Rocket Sneakers 🚀 *(TO THE MOON!)* | 75 |

---

## 🛠️ THE ENGINE BAY (CODEBASE STRUCTURE)

Wanna tweak the kick machinery, dude? Here's where the magic happens:

- [project.godot](project.godot): The engine blueprint config file. Don't break it, bro!
- [entities/player/player.gd](entities/player/player.gd): Where we control the Kickdude, compute the epic kick motions, and spawn procedural capes.
- [entities/enemy/enemy.gd](entities/enemy/enemy.gd): The brain of the target dudes. This defines how they walk towards you and how wild they flail when you launch them.
- [autoloads/global.gd](autoloads/global.gd): The epic save game manager and the database holding all your unlocked swag.
- [autoloads/audio_manager.gd](autoloads/audio_manager.gd): Plays those face-melting tunes and punchy boot-to-face sound effects.
