# The Sounds of Purgatory

## Summary

TSoP Slide Deck (Fall 2026)
<img width="1223" height="688" alt="Screenshot 2026-12-07 142206" src="https://github.com/user-attachments/assets/0db9a2a4-ae01-4ba4-a684-94c3677db249" />


## Project Resources

[Web-playable version of your game.](https://panobato.itch.io/sounds-of-purgatory)  
[Proposal](https://docs.google.com/document/d/1x-kSHI8jYrBbZdG6c_gncq-SLyfM-VUn9Ea7PKKSD08/edit?usp=sharing)

## Gameplay Explanation

<!-- **In this section, explain how the game should be played. Treat this as a manual within a game. Explaining the button mappings and the most optimal gameplay strategy is encouraged.** -->

After opening the game, it is recommended to play the tutorial. This game is played using a mouse and keyboard. 

![Main menu](gameplay/screen_main.png)

Use the mouse to offset the camera in a direction to get extra vision. 

![Mouse controls](gameplay/screen_mouse.gif)

Use WASD to move the player.

![WASD controls](gameplay/screen_wasd.gif)

Use the left mouse button to shoot. The damage the shot does is multiplied by its grade: perfect (1.5x), good (1.0x), and miss (0.5x). 

![Shoot controls](gameplay/screen_shoot.gif)

Use the space bar to dash. The dash distance increases with grade, and cooldown decreases with grade. 

![Dash controls](gameplay/screen_dash.gif)

Defeat enemies to earn XP, which unlocks cards that upgrade your player. 

![Attacking enemy](gameplay/screen_enemy.gif)

After the tutorial, enter the main game by left clicking anywhere or on the button. A timer will start to count down the wave duration. During that time, kill enemies to gain XP and unlock cards. Aim to get as many upgrades as possible before the boss encounter so that you can deal the most amount of damage fast. 

<!-- **Add it here if you did work that should be factored into your grade but does not fit easily into the prescribed roles! Please include links to resources and descriptions of game-related material that does not fit into roles here.** -->

# External Code, Ideas, and Structure

<!-- If your project contains code that 1) your team did not write, and 2) does not fit cleanly into a role, please document it in this section. Please include the author of the code, where to find the code, and note which scripts, folders, or other files comprise the external contribution. Additionally, include the license for the external code that permits you to use it. You do not need to include the license for code provided by the instruction team. -->

If you used tutorials or other intellectual guidance to create aspects of your project, include reference to that information as well.

## Jed N.

#### Plugins Used:

[Utopia-Rise's fmod-extension](https://github.com/utopia-rise/fmod-gdextension)
* FMod was used to help the audio / rhythm systems. See [Audio System](#audio-system) and [Rhythm System](#rhythm-system)

#### AI.
While I did not use AI from this project directly, I borrowed from my previous conductor and timing_judge scripts in a previous project (Exercise 3). I did use AI to help draft outlines for those scripts originally

## Ethan W.

#### Websites visited:
([Godot Gettings Started Tutorials](https://docs.godotengine.org/en/stable/getting_started/introduction/index.html)) under class syllabus in github
([Godot Engine Documentation](https://docs.godotengine.org/en/stable/index.html)) under class syllabus in github

#### Tutorials watched: 
([Make a Survivors-Like in Godot 4.5 (Full Course)](https://youtube.com/playlist?list=PLVzjdZVCXNTzgIWLj0kCoeJS-TsMwXrt3&si=m4dDJqkgo5uGLpw1)) by @GodotDevCheckpoint on Youtube
* Just watched this to get an idea

([Enemy AI Series 1: The State Machine](https://www.youtube.com/watch?v=RzUkBT7QwrU)) by @garbaj on Youtube
* Told me how to use enums and create the states

([How to Playtest Your Game the Right Way](https://www.youtube.com/watch?v=bk5tAZ-J1yg)) by @GameMakerEngine on Youtube
* I knew generally how to playtest since I am a playtester for several other small games, but I wanted to see how others would gather information and relay that to the team. 


#### Generative AI
I had ChatGPT help me solve major bugs and point out potential problem spots and a lot of spelling mistakes (I often missed a letter and was crashing out over why things weren't working). Also had it explain some parts where I was confused on, and I can explain most of the code I've done now. I have manually typed and tested everything however and I claimed responsibility for anything that happend to break. 



# Team Member Contributions

<!-- This section be repeated once for each team member. Each team member should provide their name and GitHub user information.

The general structure is 
```
## Team Member 1
### Main Role
    Brief explanation of the role and the scope of work.
### Sub-Role
    Brief explanation of the sub-role and the scope of work.
### Contributions outside of roles.
    Documentation for contributions to the project outside of the main and sub-roles.
### Joint contributions.
    What did you do that was genuinely developed in a group fashion.

###Claim 1 [Area] [Level]
    See the template below.
###Claim 2 [Area] [Level]
    See the template below.
... 

Team Member 2
  ...
...
```
-->

## Member: Joshua C. (GitHub: jjc914, Email: jjchasnov@ucdavis.edu)

### Main Role: Technical Artist

As the team's technical artist, I worked on systems that turned gameplay events into visual feedback. I also worked on the procedural environment that the player roams, using random generation to create an infinite world. My focus was on keeping the screen readable so the player can track the beat, their own attacks, and the enemies at once. 

#### VFX Architecture

VFX are decoupled from gameplay. Gameplay scripts only emit signals (e.g. an enemy's `enemy_death` and the player's `hurt`). The VFX manager listens for `SceneTree.node_added` and connects itself to the player and enemy's signals when they enter the scene ([`vfx_manager.gd` L19–39](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/vfx/vfx_manager.gd#L19-L39)). This follows the observer pattern learned from class: enemy and player scripts contain no effect code, so it is easy to add enemy types without touching VFX. 

Signals also pass along the data an effect needs. For example, on enemy death, a death particle effect plays at the enemy's body center ([`vfx_manager.gd` L42–45](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/vfx/vfx_manager.gd#L42-L45)). The manager uses the enemy's `center()` instead of its `global_position` because y-sorting moved each enemy's origin to its feet, so spawning at `global_position` would place effects on the ground ([`enemy.gd`, L59–61](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Enemies/enemy.gd#L59-L61)). The effect then frees itself on a timer ([`death_effect.gd` L6–10](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/vfx/death_effect.gd#L6-L10)).

![Enemy death effect](Comptency_Claims_Picture_Evidence/joshua_evidence/role_0.gif)

Later, I also extended the VFX manager with screen shake and an enemy spawn-in effect ([`vfx_manager.gd` L48–96](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/vfx/vfx_manager.gd#L48-L96), [`9c10d79`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/9c10d79f221504f587ff8ef07f7e628b2e620315)). Because the VFX manager is independent of gameplay systems, this only took connecting one more signal (the player's `hurt`) and adding the effect functions. The only change outside of the manager was implementing a shake offset in the camera so that shaking doesn't fight other camera effects ([`camera_control.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/camera_control.gd)). 

#### Procedural Environment

The environment is generated from noise and rendered with a custom shader ([`environment_generator.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Environment/environment_generator.gd), [`environment.gdshader`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Environment/environment.gdshader),
[`62ecbec`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/62ecbec40a9cf0fb47fac6749636a3099cfda5dd)).

The world is generated in chunks, and only those within `load_radius` (which is set to 1) chunks of the camera exist. Chunks are created and freed as the camera moves. Each chunk is generated as a 256x256 texel image, with each texel covering 8x8 world pixels. Perlin noise is used to decide where grass patches are: the shader thresholds it with a `smoothstep` edge and creates a dark rim around each patch to seperate the grass from the dirt. Variation in the grass is created by adding dark patches with a similar technique of thresholding with a fractal Perlin noise texture with 2 octaves. Variation in the dirt is created by using a second fractal Perlin noise texture with 3 octaves to brighten or darken the dirt. In addition, the last texel of each chunk is repeated in the neighboring chunk in order to maintain a perfect seam. 

For each chunk, objects are scattered randomly. Both the CPU and the GPU keep copies of each chunk's noise image, so gameplay code can ask whether a position has grass or dirt. Using this, grass and dirt have separate object pools for scattering with weighted picks. Rejection sampling places objects with a minimum radius around each object, keeping spacing semi-consistent. This radius is enforced across chunk boundaries with the conservative method of enforcing a "dead zone" of half the maximum object radius each side. 

The ground texture maintains consistency by, on chunk creation, uploading the offset noise texture depending on where in world space the chunk is being created. Variations in the grass and dirt are kept consistent by sampling the textures in world space. Each chunk's scattering is kept consistent by seeding it with the world seed and the chunk coordinates, so that any chunk generated at the same position will be the same. 

![Environment](Comptency_Claims_Picture_Evidence/joshua_evidence/role_1.png)

#### Beat-Synced Visuals

On every beat, the ground brightens and eases back down over a fraction of the beat length ([`environment_generator.gd` L307–318](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Environment/environment_generator.gd#L307-L318), shader [L58](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Environment/environment.gdshader#L58)). Only grass pulses, so it is clear that the effect is the world reacting to the rhythm. If the dirt were also flashing, it may have instead read as the screen flashing. The boss banner's warning text also flashes to the rhythm while visible ([`boss_banner.gd` L52–60](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/ui/boss_banner.gd#L52-L60)). This helps to subtly tie the rhythm element back into the visuals. 

---

### Sub-Role: Game Feel

My game feel work was focused on helping the player receive the feedback they need through color, size, motion, and sound. Every attack, dash, hit, and threat gives immediate feedback. 

#### Timing Feedback

Jed's beat indicator shows beats approaching in a diamond ring ([`31d6461`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/31d6461f6f75dad8cec982995c4c6ea3f92e025e)). I added a burst on every shot and dash that shows how well it was timed ([`timing_indicator.gd` L32–76](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Music%20%26%20Rhythm/timing_indicator.gd#L32-L76),
[`99c9dc3`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/99c9dc3c26591687cf9ee110fb2a6e1457839904),
[`7e7b871`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/7e7b871ec08a9dfbc4eef13ed2ed141752118365)). The color encodes the grade: yellow for perfect, white for good, and red for miss. Size encodes it too: a perfect burst grows to 1.4x and a good one to 1.2x, while a miss only fades, so the grade is readable even without color. Shots burst outwards and dashes burst inwards, so the two actions' feedback is distinguishable.

I also gave projectiles a different sprite for each grade ([`projectile.gd` L14–21](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/projectile.gd#L14-L21), [`1abcf87`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/1abcf87b774bc1b000882ca35d6ee1189d7071fd)): yellow for perfect, the default light blue for good, and red for miss. This keeps the grade visible after the shot leaves the player, telling the player which damage multiplier the bullet carries (1.5x for perfect, 1.0x for good, and 0.5x miss by default, modified by some cards). Perfect, good, and missed shots also play different sounds to provide audio feedback ([`sfx_manager.gd` L114–121](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/sfx/sfx_manager.gd#L114-L121), [`1abcf87`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/1abcf87b774bc1b000882ca35d6ee1189d7071fd)). 

#### Boss Telegraphing

While observing a playtester, I found that the player often ignored the text label at the top of the screen. During normal waves this is fine, since the wave timer isn't critical. However, the boss warning used the same label, and the boss spawned as soon as the last wave ended, while "BOSS INCOMING!" only replaced "WAVE COMPLETE!" 1.5 seconds later. The playtester was surprised by the boss, and almost immediately died without feeling warned. 

I replaced the existing boss warning with an animated warning banner with scrolling hazard stripes that opens before the boss appears ([`boss_banner.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/ui/boss_banner.gd), [`hazard_stripes.gdshader`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scenes/ui/hazard_stripes.gdshader)). The banner now plays for 2.5 seconds before the boss spawns, and enemy spawns pause while it is up so that the player has time to reposition ([`wave_manager.gd` L107–115](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/wave/wave_manager.gd#L107-L115)). 

During the boss fight, playtesters also commented on the lack of feedback on the boss's health. Boss health is crucial strategic information, so I added a boss health bar that replaces the wave timer during the fight ([`boss_health_bar.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/ui/boss_health_bar.gd)). A back bar holds the previous value for 0.4 seconds before draining, so the player can see how much health each burst of damage dealt, and the bar shakes in proportion to the damage to give hits a sense of weight ([`d346a81`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/d346a815dfa589c42b0743808282e69bad473dfa)).

![Environment](Comptency_Claims_Picture_Evidence/joshua_evidence/role_2.gif)

#### Misclick Prevention

The card selection screen opens mid-combat, while the player is clicking to attack on the beat. While dodging enemies, dashing, and attacking, it is very common for players to miss the moment they level up. If they were preparing the left click, they may accidentally select an upgrade they didn't mean to. In fact, this was observed many times in early playtesting sessions. So, I made it so that clicks are ignored for 1 second after the screen opens. I chose 1 second because it is very rare for players to intentionally click an upgrade so quickly, and 1 second is usually enough time for the person to realize that they need to select an upgrade ([`main.gd` L149–154](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/main.gd#L149-L154),
[`1abcf87`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/1abcf87b774bc1b000882ca35d6ee1189d7071fd)). I used the same delay on the death screen. 

---

### Contributions outside of roles.

#### Player Attack Rework

Previously, the player could hold down the attack button and fire on a cooldown, with damage scaling by timing. However, this felt like attacking was only loosely affected by timing. So, after discussing with the team, I reworked the attack to only allow one shot per beat on mouse down, with damage based on timing ([`99c9dc3`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/99c9dc3c26591687cf9ee110fb2a6e1457839904)). Each shot is assigned its nearest beat, and subsequent shots on the same beat are ignored. This ties attacking directly to the rhythm. 

With one shot per beat, the cards that modified fire cooldown no longer did anything. I took note of this for the time being, and later replaced it with multishot modifiers, which modified the number of bullets fired each attack ([`fe0c3de`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/fe0c3de2a52a8d110a1620470eefe39f7d2f15e0)). 

#### Asset Creation

I drew the [rock](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/assets/sprites/environment/rock.png) and [tree](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/assets/sprites/environment/tree.png) sprites ([`3cfeb6a`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/3cfeb6af33c5098beddf7449acb309c1bcf923d2)), and recolored Cory's [projectile sprite](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/assets/sprites/MC%20and%20Projectiles/projectile.png) into yellow [perfect](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/assets/sprites/MC%20and%20Projectiles/projectile_perfect.png) and red [miss](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/assets/sprites/MC%20and%20Projectiles/projectile_miss.png) variants for timing feedback. I also generated and tuned six sound effects using [Bfxr](https://www.bfxr.net/): the perfect, good, and missed shot sounds (`ShootPerfect.wav`, `ShootGood.wav`, `ShootFail.wav`), enemy hit and death (`EnemyHit.wav`, `EnemyDeath.wav`), and player hit (`PlayerHit.wav`) ([`1abcf87`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/1abcf87b774bc1b000882ca35d6ee1189d7071fd)). Bfxr grants full rights to sounds made with it, for any purpose.

---

### Joint contributions.

#### SFX System

I created the SFX manager (based on the same architecture as the VFX manager) and added the first few sounds ([`1abcf87`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/1abcf87b774bc1b000882ca35d6ee1189d7071fd)). Brian extended it with additional signals and the remaining sounds ([`3b165df`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/3b165df3ebe302565a3711aee8dc6870028e89eb)). 

#### Timing Indicator

The first version of the timing indicator was created by Jed. I added the graded bursts as described above. 

---

### Claim 1: Versioning and Team Development - Mastered

**GitHub Username:** jjc914

**Relevant Game System(s):** Team development workflow

#### Claim

I am claiming Mastered in Versioning and Team Development for keeping my work integrated safely with a six-person team. I worked on one feature branch per major change, rebased onto `main` before opening a pull request so that conflicts can be resolved and tested on my branch before merging onto `main`. The team communicated on Discord to provide changelogs for each pull request.

#### Technical Approach

In order to keep the `main` branch clean, I used one branch per feature, named for the feature ([`Enemy-VFX`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/9), [`Beat-VFX`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/10), [`Environment`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/12), [`VFX-details`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/16), [`screen-shake`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/19), [`multishot`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/20), [`Enemy-Fixes`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/23), [`Death-Screen`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/26), [`Tutorial-Fixes`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/28)), merged through pull requests, with commit prefixes describing the nature each change. The only exception to this rule are documentation-only README changes, since they are low-risk. I rebased my feature branches onto the latest `main` and resolved any conflicts locally, where I could open the project in Godot and check that scenes still ran correctly. This let me easily merge back into `main` without any merge conflicts, since they were all already resolved on my branch. For each larger pull request, I also posted a changelog on our team Discord so teammates knew what had changed.

#### Development and Iteration

Throughout the course of the project, this strategy of using feature branches and rebasing before merging was effective, but it wasn't perfect. There were times where my pull requests would have a design conflict with other work. In such cases, I would open the pull request and send the changelog in our team Discord. Then, I would wait for a teammate to try it before merging. For example, my [`Beat-VFX`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/10) branch reworked shooting to one shot per beat, which affected other teammates' upgrade work. So, I sent a changelog to the group chat and asked for feedback: [Beat-VFX changelog](Comptency_Claims_Picture_Evidence/joshua_evidence/claim1_0.png). Ethan tested it and gave feedback on timing windows, difficulty, and readability: [PR feedback and confirmation](Comptency_Claims_Picture_Evidence/joshua_evidence/claim1_1.png). With the team aware of the change, I merged the pull request ([`f0f8cef`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/f0f8ceff50c73900f5958a10e2003e6b686a027f)), and later replaced the fire-rate upgrades with multishot ([`fe0c3de`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/fe0c3de2a52a8d110a1620470eefe39f7d2f15e0)). Before merging, I also had to resolve a code conflict by merging `main` into the branch ([`1192388`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/119238806a701b10b12c8ccabf9d93f96f26ba88)).

#### Testing and Evaluation

I merged a total of 9 pull requests, 8 of which merged cleanly. The conflict case is discussed above. None of my merges required a follow-up fix to `main`, so I think that it was a pretty effective solution. However, there are some ways to improve on it. Our pull requests rarely required review before merging. Changelogs coordinated who was working on what, but there was no mechanism in place to ensure that the changes worked and is compatible with main. A rule of one reviewer per pull request (enforcable with GitHub) could have improved our repository management. 

#### Your Contribution

I wrote the commits and the PRs. I used AI to help resolve difficult conflicts when rebasing my feature branch to the current `main`. 

#### Supporting Evidence

- [`Enemy-VFX`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/9), [`Beat-VFX`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/10), [`Environment`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/12), [`VFX-details`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/16), [`screen-shake`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/19), [`multishot`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/20), [`Enemy-Fixes`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/23), [`Death-Screen`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/26) - Pull requests I made to merge feature branches.
- [Beat-VFX changelog](Comptency_Claims_Picture_Evidence/joshua_evidence/claim1_0.png) - An example of a changelog I sent after making a pull request that conflicted with other work.
- [PR feedback and confirmation](Comptency_Claims_Picture_Evidence/joshua_evidence/claim1_1.png) - The feedback I got after making the above pull request.

---

### Claim 2: Code Standards and Review - Developed

**GitHub Username:** jjc914

**Relevant Game System(s):**

#### Claim

I am claiming Developed in Code Standards and Review for keeping my code clean and cleaning up shared code before extending it. I kept code with the GDScript style guide and kept responsibilities seperate, so that my changes and later changes would be easy to make and review. 

#### Technical Approach

Before adding timing bursts, I cleaned up `timing_indicator.gd` and `timing_indicator_beat.gd` by removing Godot template comments, leftover `pass` statements, and a stray `;` ([`0d11290`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/0d11290e5db931be7ab72ba34d3e521f492dbcf1)). I added static types and return types, and renamed the unused `delta` parameter to `_delta`, following the style guide's convention for unused parameters. I also rewrote the approach speed to use a `approach_speed` parameter, enabling tuning of the parameter and making the code more readable. 

I also tried to enforce the GDScript style guide on the code in the code base. For example, I renamed `waveManager.gd` to `wave_manager.gd` to match the snake_case file names used everywhere else in the project and in the style guide ([`a7e5333`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/a7e5333143a014deaf21d210b1fe29848254c32a)).


#### Development and Iteration

Most of these changes came from problems I hit while working on a related system: I cleaned up `timing_indicator.gd` and `timing_indicator_beat.gd` because I was developing the beat indicator feedback. 

During the process of development, I also identified dead code created by my own change. When I reworked shooting to one shot per beat, I flagged how the change made `attack_cd` and the fire-rate upgrades ineffective in a code comment ([`99c9dc3`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/99c9dc3c26591687cf9ee110fb2a6e1457839904)) and in my changelog to the team. When I replaced those upgrades with multishot, I removed the dead cooldown logic ([`fe0c3de`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/fe0c3de2a52a8d110a1620470eefe39f7d2f15e0)).

#### Testing and Evaluation

Before each refactor, I would make sure I understand the expected behavior by playtesting the system and reading the code. Then, I would make sure that each refactor kept the same existing behavior. For example, after my `timing_indicator.gd` changes, I made sure the timing indicator still worked as it did before.

While I tried to keep my code clean and up-to-standard, it still has its limitations. We did not have a formal review pipeline for each pull request, and most pull requests were merged by its own author. I was also somewhat inconsistent with my own commit messages: I used `feat:` and `refactor:` prefixes, but some commits, such as [`38a69c8`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/38a69c8320ed7dd297079c49d6c648363b688ad3) ("minor changes"), describe behavior changes too vaguely, and commits sometimes include more changes than described in its message. Better and more frequent commit messages would make my changes easier to review by others.

#### Your Contribution

The timing indicator was originally written by Jed. The code changes and comments are my own. 

#### Supporting Evidence

- [`0d11290`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/0d11290e5db931be7ab72ba34d3e521f492dbcf1) - The commit where I cleaned up `timing_indicator.gd` and `timing_indicator_beat.gd`.
- [`a7e5333`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/a7e5333143a014deaf21d210b1fe29848254c32a) - The commit where I renamed `waveManager.gd` to `wave_manager.gd`.
- [`99c9dc3`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/99c9dc3c26591687cf9ee110fb2a6e1457839904) - The commit where I flag the dead `attack_cd`.

---

### Claim 3: Interaction Design - Mastered

**GitHub Username:** jjc914

**Relevant Game System(s):** Timing feedback, boss telegraphing, boss health bar, card selection

#### Claim

I am claiming Mastered in Interaction Design for designing the feedback that gives the player effective and actionable feedback in a game where attention is already divided between moving, dodging, and timing. My core decision was to deliver information through more than one channel, and make critical information obvious at a glance. I made these decisions from playtest observation and feedback, considered alternatives, and evaluated the results. 

#### Technical Approach

In our game, attention is heavily divided between several core systems: the player must track the beat, their own and enemies' attacks, and game state information such as xp, health, and wave duration left. For example, after my first version of timing feedback, Ethan's playtest feedback stated that it was "difficult to keep an eye on the metronome while shooting, and while moving, AND while avoiding enemy projectiles" ([feedback](Comptency_Claims_Picture_Evidence/joshua_evidence/claim1_1.png)). One solution to this problem I used was to use redundant channels for timing. Instead of making the indicator larger or adding more, I put timing grader feedback in three seperate places. First, the indicator burts themselves encoded the grade in color and size ([`timing_indicator.gd` L32–76](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Music%20%26%20Rhythm/timing_indicator.gd#L32-L76)). Shots burst outwards and dashes inwards, so the two actions are distinguishable. The player is usually near the center of the screen, so placing the indicator around the player keeps it easy to see. Second, I gave the projectiles themselves color ([`projectile.gd` L14–21](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/projectile.gd#L14-L21)). This way the player can see the damage of each bullet after they leave the player for as long as the shot travels. Third, I gave each grade its own sound ([`sfx_manager.gd` L114–121](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/sfx/sfx_manager.gd#L114-L121)). Perfect, good, and missed shots each play different sounds, which provide audio feedback on top of the visual feedback.

During another playtesting session, one playtester war surprised by the sudden appearance of the boss. In reality, the boss warning originally shared the timer label at the top of the screen, which players learn to mostly ignore during normal waves. I replaced it with a dedicated banner with scrolling hazard stripes, pulsing on the beat ([`boss_banner.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/ui/boss_banner.gd)). Additionally, I gave the player time to react by making the banner play for 2.5 seconds before the boss spawns, during which enemy spawns are paused so the player can reposition ([`wave_manager.gd` L107–115](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/wave/wave_manager.gd#L107-L115)). The same playtesting session revealed that although the lack of health indication was fine during normal waves, having no damage health indication during the boss fight felt stressful and unresponsive. So, I added a boss health bar ([`boss_health_bar.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/ui/boss_health_bar.gd)) that replaces the wave timer during the fight, which provides feedback when you damage the boss.

A playtesting session Ethan ran revealed that some players would accidentally click on upgrades while trying to attack to the rhythm ([feedback](joshua_evidence/claim3_0.png)). So, clicks are ignored for 1 second after the card selection screen opens ([`main.gd` L149–154](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/main.gd#L149-L154)) to prevent misclicks. 

Ethan suggested using a timing indicator around the cursor to help focus attention on the rhythm indicator, but he worried it might confuse players. I agreed: with the cursor moving around to attack enemies, attaching moving graphics may just distract the player instead of helping them. So, I implemented the projectile and sound changes instead. 

Additionally, instead of creating a banner for when the boss spawns, I originally considered just adding the 2.5 second warning, and reusing the same label for the warning text (since the boss used to spawn immediately when the wave timer ran out, and the warning text showed 1.5 seconds after the boss spawned). However, it was clear that not only was the lack of warning the issue, but also the placement of the warning. So, adding a warning directly in the middle of the screen with bright colors would make sure the player is prepared for the upcoming challenge. 

#### Development and Iteration

My first version of the timing feedback added bursts to Jed's beat indicator ([`99c9dc3`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/99c9dc3c26591687cf9ee110fb2a6e1457839904), [`7e7b871`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/7e7b871ec08a9dfbc4eef13ed2ed141752118365)). I then adjusted them to start from where the beat was consumed and fade in and out more smoothly ([`38a69c8`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/38a69c8320ed7dd297079c49d6c648363b688ad3)). Afterwards, Ethan's feedback showed that a single method of feedback wasn't enough, so I added grade colors to the projectiles themselves and graded shot sounds ([`1abcf87`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/1abcf87b774bc1b000882ca35d6ee1189d7071fd)).

While observing a playtester, I saw them ignore the boss warning, get surprised by the boss, and die almost immediately. I implemented the banner, the spawn pause, and the boss health bar in response to thier comments ([`d346a81`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/d346a815dfa589c42b0743808282e69bad473dfa)). While testing the banner, I also discovered a first-wave edge case trying to put the boss wave first for ease of playtesting. I fixed it by deferring the warning until the scene was ready ([`wave_manager.gd` L93–97](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/wave/wave_manager.gd#L93-L97)). 

Accidental card picks were observed in both external playtesters, and by myself personally in early playtests. I added the 1-second delay in [`1abcf87`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/1abcf87b774bc1b000882ca35d6ee1189d7071fd), then reused it on the death screen ([`1808a31`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/1808a310c1425b6f9c7a2ec8f832187e74109ab5)). Cory later reused the same pattern on the win screen ([`win_screen.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/ui/win_screen.gd)).

#### Testing and Evaluation

Later playtests showed that the timing feedback was effective at communicating the rhythm. At the Final Festival, players were able to effectively act on-beat, even though sound cues were limited due to the environment. Additionally, players no longer suddenly died to the boss on-spawn. Instead, some may have been surprised by the banner itself, but by the time the boss spawned, was mostly ready and positioned for the fight. Finally, after the implementation of the 1 second click delay, there has been no instances of accidental card pickups seen during playtesting. Also importantly, no players have been impacted by the 1 second of click rejection, which indicates that the duration was chosen well. 

One thing that I would improve is the leveling up feedback. Many bullet heavens have enemies drop XP pellets that the player can collect to gain the XP. I think that this is to give the player a sense of how much XP they are picking up, and to add to the satisfaction that is associated with the genre. Our game does not use the same kind of feedback through XP pellets, so it's a little bit more difficult gauging how much XP you are gaining while killing enemies. Some sort of feedback beyond the XP bar that helps the player get a feeling of how much XP they're receiving would be helpful, such as if "souls" drop from dead enemies that travel to the player, which scales in color, size, or amount with XP. 

#### Your Contribution

I designed the systems of feedback. `hazard_stripes.gdshader` is generated with the assistance of AI. Art (i.e. the bullet recolors) was done by me. The first few sounds ([`1abcf87`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/1abcf87b774bc1b000882ca35d6ee1189d7071fd)) including the bullet grade SFX were created by me using [Bfxr](https://www.bfxr.net/). 

#### Supporting Evidence

- [Ethan's playtest feedback](joshua_evidence/claim1_1.png) - The feedback from Ethan's playtest that motivated more grade feedback channels. 
- [`1abcf87`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/1abcf87b774bc1b000882ca35d6ee1189d7071fd) - Projectile grades, shot sounds, and the misclick delay.
- [`d346a81`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/d346a815dfa589c42b0743808282e69bad473dfa) - Boss warning banner, spawn pause, and boss health bar.

---

## Member: Brian Phan (GitHub: brianphan2005, Email: brphan@ucdavis.edu)

### Main Role: Procedural Content Generation

In my main role, I built the procedural card generator that creates each three-card selection every time you level up ([`card_deck.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/card_deck.gd)) Instead of shuffing the deck or randomly selecting from a fixed list, each selection is generated based on a combination of the player's level, the cards they already have, their HP, and how accurate the player has been hitting the beat.

For each selection, the generator:

- Filters out cards above the player's level, cards at their stack limit, and cards whose required cards aren't owned ([L86–94](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/card_deck.gd#L86-L94))

- Rolls a rarity for each slot from base odds of 70/22/7/1. Being more accurate and high level increases the rarity of rare and legendary cards. ([L96–104](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/card_deck.gd#L96-L104))

- Picks a card of that rarity through weighted odds where card sthat share tags are more likely, "safer" cards are favored for struggling players and vice versa, and a card that passed over last hand is half as likely to show up in the next. ([L126–150](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/card_deck.gd#L126-L150))

- Guarantees a defense card when the player is below 40% HP.

Each card is a CardData resource with rarity, weight, min level, stack limit, tags, and stat bonuses ([`card_data.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/card_data.gd)). 

Every card file in resources/cards/ joins the pool automatically ([L42–51](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/card_deck.gd#L42-L51)), so adding a card needs no code. Setting run_seed on the Main node replays the same exact card draws for testing and debugging ([`main.gd` L35](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/main.gd#L35)).

I also designed 12 of the upgrade cards: Heavy Notes, Light Feet, Projection, Quick Recovery, Thick Skin, Second Wind, Soft Miss, Encore, Overture, Staccato, Fortissimo and Maestro ([`f13c6ac`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/f13c6ac3f11adcf4f146ba3920836257f7becdec)).

The generator was added in [`b26978b`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/b26978b8a243231fb011e63b12fffa139dac674e) and merged through [PR #11](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/11).

---

### Sub-Role: Audio

In my audio sub-role, I made sure to include audio for every important action so that players can follow the battle by ear along with sight. I extended the team's already existing SFX manager from 6 to 24 sounds and added the signals that let enemies, the boss, and the main scene trigger sounds without any audio code.

#### Sound Coverage

Joshua created the SFX manager and the first six sounds ([`1abcf87`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/1abcf87b774bc1b000882ca35d6ee1189d7071fd)) and I added the remaining 18 ([`3b165df`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/3b165df3ebe302565a3711aee8dc6870028e89eb)) using Bfxr, the same tool Joshua used so they match in style and tone. They are grouped in the Inspector so each one is easy to find and swap ([`sfx_manager.gd` L19–51](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/sfx/sfx_manager.gd#L19-L51)):

- Player: dashes graded Perfect, Good, and Miss, death, and level up
- Enemies: melee enemy wind up, ranged enemy shot, summoner's summon
- Boss: spawn, lunge wind up, slam warning, hazard explosions, death
- UI and stingers: card hover, card select, menu buttons, wave complete, boss incoming

#### Playback Rules

- Pausing: UI sounds keep playing while the game is paused, gameplay sounds pause and resume with the game ([`sfx_manager.gd` L158–175](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/sfx/sfx_manager.gd#L158-L175))
- Voice limit: at most 5 copies of the same sound plays at once to prevent distortion
- Variation: each sound gets a small random pitch change to prevent redundancy along with the card select sound rising in pitch with the cards rarity
- Volume bus: all sound effects go through an SFX bus, ready for a volume setting

---

### Contributions Outside of Roles

#### Fixing parse errors on fresh clones

Opening the project without Godot's .godot cache, as on a fresh clone, produced parse errors in five scripts. Three lines were the cause of this since they used := to infer a type from the Conductor autoload, which Godot couldn't resolve before its cache exists. The other two scripts failed because they depend on player.gd. Writing the types explicitly fixed it ([`player.gd` L196](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/player.gd#L196), [`timing_indicator_beat.gd` L17](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/Music%20%26%20Rhythm/timing_indicator_beat.gd#L17), [`environment_generator.gd` L314](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/Environment/environment_generator.gd#L314)).

---

### Joint Contributions

#### SFX System

Joshua created the SFX manager (based on the VFX manager) and the first six sounds. I extended it with the new signals, playback rules, and the remaining 18 sounds.

#### Level Up Cards

The card screen (card.gd) and the original CardData was initially built by Cory before my generator. Joshua converted the fire-rate cards to multishot ([`fe0c3de`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/fe0c3de2a52a8d110a1620470eefe39f7d2f15e0)). Jed added two extra cards ([`e1073e9`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/e1073e9d9c1fa110b9994bd872876366407ceabe)). Cory added the sprites to the card art along with four extra cards ([`97d9989`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/97d9989ac2bdf7121a1504d4534ff603a0b255c8)).

---

### Claim 1: System Interrelations - Developed

**GitHub Username:** brianphan2005

**Relevant Game System(s):** Card generation, timing, leveling, pausing, sound effects

#### Claim

I am claiming Developed in System Interrelations for connecting the procedural card generator and the sound effects to the team's timing, leveling, pause and card-screen systems, and for designing those connections so later changes to the other systems didn't break mine.

#### Technical Approach

The card generator builds each hand from inputs owned by other systems:

- Timing: every shot and dash records its grade in PlayerStats ([`player_stats.gd` L127–134](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/player_stats.gd#L127-L134)). Better accuracy raised the odds of rare and legendary cards ([`card_deck.gd` L96–104](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/card_deck.gd#L96-L104)). The counts resets after each selection ([`main.gd` L138](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/main.gd#L138)), so it only reflects the most recent round

- Health: below 40% HP, the hand always includes a defensive card ([`generate_hand()` L53–84](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/card_deck.gd#L53-L84)).

- Pausing: UI sounds keep playing while the game is paused and gameplay sounds pause with the game ([`sfx_manager.gd` L158–175](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/sfx/sfx_manager.gd#L158-L175)).

#### Development and Iteration

Two later changes to other systems show the consequences were handled. When Joshua changed shooting to one shot per beat, the fire-rate cards stopped doing anything, and he converted them to multishot ([`fe0c3de`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/fe0c3de2a52a8d110a1620470eefe39f7d2f15e0)). Because the generator reads cards as data, that change and teammates adding six new cards needed no changes to card_deck.gd.

#### Your contribution

I designed and built the card generator and the connections above, and extended Joshua's SFX manager. I designed the logic for the card generator by myself and then used the assistance of Claude to guide me through errors. I made the design decisions, integrated it with the team's systems and tested it in Godot.

---

### Claim 2: Versioning and Team Development - Developed

**GitHub Username:** brianphan2005

**Relevant Game System(s):** Team development workflow

#### Claim

I am claiming Developed in Versioning and Team Development for delivering both of my features, the card system and the sound effects, through feature branches and pull requests, and for integrating my work with teammates' existing systems instead of replacing them.

#### Technical Approach

I opened a pull request for each feature. The card generator went through the `card-system` branch and [PR #11](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/11) ([`f13c6ac`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/f13c6ac3f11adcf4f146ba3920836257f7becdec) for the cards, [`b26978b`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/b26978b8a243231fb011e63b12fffa139dac674e) for the generator). The sound effects went through their own branch and [PR #17](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/17) ([`3b165df`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/3b165df3ebe302565a3711aee8dc6870028e89eb)). The `card-system` branch was shared: Jed added his rhythm-upgrade cards on top of my commits ([`e1073e9`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/e1073e9d9c1fa110b9994bd872876366407ceabe)), so his cards and my generator arrived in `main` together without either of us overwriting the other. PR #17's description is split into "SFXManager changes" and "Bug Fix" sections, so the parse-error fix can be seen separately from the feature work.

The sound effects work built directly on Joshua's SFX manager ([`1abcf87`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/1abcf87b774bc1b000882ca35d6ee1189d7071fd)). I kept his export slots and functions and extended them ([`3b165df`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/3b165df3ebe302565a3711aee8dc6870028e89eb)), so the 6 sounds he had already assigned in `main.tscn` stayed connected.

#### Development and Iteration

I had first written a separate audio system. When Joshua's SFX manager reached `main`, I dropped mine rather than merge both, since two managers would have played every sound twice. Applying changes while the Godot editor was open caused the editor to overwrite `project.godot` and drop a new autoload, so I learned to close Godot before applying changes that touch project settings. The `card-system` branch was also once merged straight into `main` and had to be reverted ([`8c2939c`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/8c2939c437d15e2c58ca288c142cfb336722e46f)) before it went in properly through PR #11, which showed why merging through a pull request matters. Before committing the sound effects, I kept two things out of the commit: Godot's `.godot` cache (already in `.gitignore`) and an old copy of the whole project that had been unzipped inside my working folder by mistake, which would have added about 60 MB of duplicate files and old scripts.

#### Testing and Evaluation

Neither pull request was reviewed: Jed merged both, with no review comments or approvals. My own process also had gaps. PR #11's description is a single line, so a reviewer couldn't see what changed without reading the diff. Neither pull request had a testing checklist. The sound effects branch is named `origin/sfx_manager`, which is easy to confuse with Git's remote-tracking names, and `3b165df`'s commit message is a full paragraph instead of a short summary. Next time I would write a full description with a testing checklist, keep commit subjects short, and ask a teammate to review before merging.

#### Your Contribution

I made the commits and branches and opened both pull requests; Jed merged them.

#### Supporting Evidence

- [PR #11](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/11) - The card system, shared with Jed's rhythm upgrades.
- [PR #17](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/17) / [`3b165df`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/3b165df3ebe302565a3711aee8dc6870028e89eb)

---

### Claim 2: Design Context - Developed

**GitHub Username:** brianphan2005

**Relevant Game System(s):** Card generation

#### Claim

I am claiming Developed in Design Context for placing the card generator in the context of its genres (survivors-likes and roguelite card drafts, and rhythm action games) and adapting their conventions to a rhythm game, where skill is measured by timing rather than survival alone.

#### Technical Approach

- **A choice between a few upgrades on each level-up** is the core loop of survivors-likes such as *Vampire Survivors*. I originally planned a shop between waves, closer to *Balatro*, but moved to level-up cards because short, frequent choices match the genre and the team's existing card screen.
- **Rarity tiers with changing odds** are common in roguelite drafts: *Balatro*'s higher item tiers become more likely over a run, and *Slay the Spire* raises the chance of a rare card each time one isn't offered. Our odds rise with level ([`card_deck.gd` L96–104](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/card_deck.gd#L96-L104)).
- **Synergy and prerequisites:** *Hades* builds runs around god-specific boons and Duo boons that require two gods. Our tag-based synergy weighting ([L126–150](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/card_deck.gd#L126-L150)) and the `requires` field in `CardData` support the same kind of build identity.
- **The adaptation for rhythm:** in those games, a luck stat or run progress drives rarity. In rhythm action games like *Crypt of the NecroDancer*, staying on the beat is the rewarded skill (its coin multiplier grows while you keep the rhythm and resets when you miss). I combined the two: timing accuracy feeds the rarity odds, so hitting the beat earns better upgrades, not just more damage.

#### Development and Iteration

The human-centered context shaped two decisions. Survivors-likes are played across a wide range of skill, and a rhythm requirement adds a second skill some players struggle with, so struggling players see more "safety" cards and get a guaranteed defensive card at low HP instead of facing weaker enemies. For the same reason, I limited the final pool to stat-boost cards: players already track movement, enemies and the beat, and cards with new mechanics would add more to keep track of.

#### Your Contribution

The genre comparison and the decisions to move from a shop to level-up cards and to keep the pool to stat boosts were mine.

#### Supporting Evidence

- [`card_deck.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/card_deck.gd) - The generator.
- [`resources/cards/`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/tree/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/resources/cards) - The card data, with rarity and tags.

---

### Claim 4: Interaction Loops - Developed

**GitHub Username:** brianphan2005

**Relevant Game System(s):** Level-up card loop, core combat loop

#### Claim

I am claiming Developed in Interaction Loops for designing the level-up card loop inside the game's core loop, with one reinforcing and one balancing feedback loop, and for keeping the core loop readable when the card screen interrupts it.

#### Technical Approach

The core loop is: shoot on the beat → kill enemies → gain XP → level up → choose a card → get stronger → shoot again. The card generator adds two feedback loops to it:

- **Reinforcing loop:** every shot and dash records its timing grade ([`player_stats.gd` L127–134](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/player_stats.gd#L127-L134)), and better accuracy raises the odds of Rare and Legendary cards ([`card_deck.gd` L96–104](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/card_deck.gd#L96-L104)). Playing on the beat makes the player stronger, which makes the next level come faster.
- **Balancing loop:** struggling players see more "safety" cards, and below 40% HP a defensive card is guaranteed ([`generate_hand()` L53–84](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/card_deck.gd#L53-L84), [`_card_weight()` L126–150](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/card_deck.gd#L126-L150)). This helps players recover instead of falling further behind.
- **Interruption:** the card screen pauses the combat loop. Level-ups that arrive together queue up ([`main.gd` L116](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/main.gd#L116)), and UI sounds keep playing during the pause while gameplay sounds wait ([`sfx_manager.gd` L158–175](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/sfx/sfx_manager.gd#L158-L175)), so the player gets feedback for the choice and combat resumes where it left off.

#### Development and Iteration

My first design was a shop between waves. I moved the choice onto level-ups so it happens inside the combat loop, at a steady rhythm, instead of in a separate phase. A reinforcing loop can snowball, so I kept its effect modest: Rare-or-better odds go from about 8% at level 1 with average timing to about 16% at level 10 with mostly Perfects. Accuracy also resets after each hand ([`main.gd` L138](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/main.gd#L138)), so the loop responds to recent play and one good stretch doesn't carry a whole run.

#### Testing and Evaluation

The reinforcing loop may be too subtle to notice: nothing tells the player that their accuracy improved their cards. Showing the player's accuracy on the card screen would make the loop visible.

#### Your Contribution

I designed the loop structure and the feedback rules. I designed the logic by myself and I used the assistance of Claude to guide me through errors. The core combat loop, XP and leveling were built by teammates.

#### Supporting Evidence

- [PR #11](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/11) / [`b26978b`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/b26978b8a243231fb011e63b12fffa139dac674e) - The level-up card loop.
- [`card_deck.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/1cdd74b134e3e5f276360d912347788ed50e8d18/the-sounds-of-purgatory/scripts/card_deck.gd) - The reinforcing and balancing rules.

---

## Member: Ethan W. (Github: Etnwong, Email: etnwong@ucdavis.edu)

Before going in, please refer to the [abbreviations](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Feedback%20%26%20Abbreviations.png) if you do encounter one of these. 

### Main Role: AI & Behavior Designer
My main role was being the AI & Behavior Designer, I was responsible for designing, implementing, and modifying the enemies and bosses of the game. Or to put it in simpler terms, making sure the antagonists are interactive and "intelligent" at deciding what action to take when it comes to an interaction with the player. 

Work that I did:

* Melee Enemy AI: Implementation of the melee enemy's movement, strafing, and lunging behavior. ([`72741e8`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/72741e8fb1cf49d7040161baf80ac251ff6bc3b1))
* Ranged Enemy AI: Implementation of the ranged enemy's movement, preferred distance, and projectiles being fired [synchronizing with the music](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/ad73c78870faa8b824b1b0aca1a7d3d6d15aa9aa/the-sounds-of-purgatory/scripts/Enemies/ranged_enemy.gd#L46-L66). 
* Summoner Enemy AI: Implementation of the summoner enemy's states (`APPROACH`, `PREPARE_SUMMON`, `SUMMON`, `RECOVER`) and movement, preferred distance, ability to spawn minions, and manage the number of minions. (Example of the enemy's state logic [summoner.gd](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/ad73c78870faa8b824b1b0aca1a7d3d6d15aa9aa/the-sounds-of-purgatory/scripts/Enemies/summoner_enemy.gd#L56-L80))
* Melee Boss AI: Design and implemented the boss' attack states (`APPROACH`, `STRAFE`, `LUNGE_WINDUP`, `LUNGE`, `LUNGE_RECOVERY`, `SLAM_WINDUP`, `SLAM_RECOVERY`). ([melee_boss.gd_L71-124](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/ad73c78870faa8b824b1b0aca1a7d3d6d15aa9aa/the-sounds-of-purgatory/scripts/Enemies/Bosses/melee_boss.gd#L71-L124) and [melee_boss_hazard](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/Enemies/Bosses/melee_boss_hazard.gd))
* Ranged Boss AI: Design and implemented the boss' attack states (`APPROACH`, `STRAFE`, `TELEGRAPH`, `RAPID_FIRE`, `RECOVERY`). ([ranged_boss.gd_L67-96](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/ad73c78870faa8b824b1b0aca1a7d3d6d15aa9aa/the-sounds-of-purgatory/scripts/Enemies/Bosses/ranged_boss.gd#L67-L96))
* Music Synchronization: Connecting the enemy attacks to the game's beat system so that certain actions done by the enemies occur on beat with the music. (An example is MB's [ground slam](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/ad73c78870faa8b824b1b0aca1a7d3d6d15aa9aa/the-sounds-of-purgatory/scripts/Enemies/Bosses/melee_boss_hazard.gd#L26-L33))

I also worked on organizing the enemy scripts by separating the shared functionality from enemy specific behavior. For example, the common enemy functionality was kept in `enemy.gd`, but individual enemy types handled their own AI in separate scripts. The reason for multiple different types of enemies came from group ideas, we wanted multiple types of enemies to behave differently from each other to create opportunities for the player to react differently to each threat. 

### Sub Role: Gameplay Testing
My subrole was being the primary gameplay tester. I tested the different enemy behaviors, boss encounters, music beat systems, and overall gameplay mechanics to *try* and identify problems and determine if that feature behaves as intended. However, one playtester is not ideal, , so I had several people test out my game and provide feedback using a google form (Found [here](https://forms.gle/2aF2RYcFVUPH4LUJ7)). Additionally, I provided feedback on how the game felt in different stages, offered ideas for balancing, and noted any bugs that I may have found . 

Work that I did: 

* Checking whether enemies moved and attacked properly
* Verifying that ranged enemies spawned and fired their projectiles properly
* Verifying that enemies dissappear after a boss is defeated
* Testing whether summoner enemies spawn the minion enemy at the correct positions.
* Testing the boss attack patterns and state transitions
* Checking whether projectiles traveled in intended directions
* Gathering and evaluating feedback from others on boss difficulty (Too easy or too hard to avoid)
* Providing my own feedback and thoughts on what is going on
* Testing wave progression and boss-death behavior (although the double heart bug slipped past me and was only discovered during the festival)
* Keep track of a google form for providing feeback. The form can be found [here](https://forms.gle/iFEC7zg27N3zNRGf8).

Other problems I often encountered was projectile issues (like spread calculations and sometimes just shooting the other way???) and boss states not correctly changing.  More specific bugs I encountered are listed below. 

Some notable bugs I found: 
* Player teleporting to a summoner enemy
  - Fixed by Jed
  - This was because the minion was being created in the center where the player was, and then teleporting to where the summoner wanted it to be. But accidentally brings the player since they have collision, making it appear that the player "teleported".
  - Picture proof can be found [here](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Jed%20Solves%20More%20Bugs!.png) (Continuation of ([this image](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Some%20Bugs%20I%20Discovered.png)).
* Only the ranged enemy not despawning
  - Fixed by Jed
  - This was because it wasn't in the enemies group...
  - Picture proof can be found [here](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Jed%20Solves%20R%20Not%20Despawning.png).
* Melee enemies and minion enemies "cling" to the player
  - We decided to keep this bug in the game because it gave the illusion that the souls were trying to grab onto you
  - It was funny

Other Minor Bugs that were eventually ***SQUASHED*** / Feedback for overall game
* Bugs discovered from testing the movements and attacks of melee boss. Proof can be found [here](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Some%20Bugs%20I%20Discovered.png).
* The MB lunge colliding with the player before "disappearing"
* RB deciding it was a good idea to just move to the player to give a hug instead of being the big bad scary menance that is supposed to shoot a bajillion projectiles.
* "The game is a good pace slowly introducing the ranged guys and then later the summoner" - Roommate
* "I liked how the bosses moved sporadically" - Coworker #1
* "Why is it so scary?" - My Other Roommate
* "You need better music" - Coworker #2 (None of us are music majors for this reason 😭)

A quick test of MB initially (accidentally set `strafe_speed` to 2400.0 instead of 240.0)
<img width="1223" height="688" alt="b7uvmp" src="https://github.com/user-attachments/assets/ade6ae9c-615f-4ff0-a776-a519cc3e13e3" />


A funny way to defeat it (Just stand still)
<img width="1223" height="688" alt="b7uvsd" src="https://github.com/user-attachments/assets/7d720dea-3ee7-4b37-93ea-9b1aec842a8b" />


#### Thanks to everyone who playtested and any of the team members who found fixes to the bugs (Jed MVP).

### Contributions outside of roles
Although my main role was AI & behavior design, I also wanted to implement a dash mechanic to help the player get out of tight situations. The dash mechanic I had was to give the player a way to maneuver out of enemyt attacks and to reposition if they needed to (especially for the bosses I had in mind). I had set up the initial dash functionality, which included the movement behavior, the cooldown, and initially, a blue trail.

The dash mechanic was built further upon by Jed, eventually featuring the perfect/good/bad beat system and the duration of the dash was changed based on the beat system. The color trail also was changed to help convey to the player that it was "perfect" and for consistency reasons. 

### Joint Contributions

#### Enemies/Bosses
Aiden had created a basic enemy that moved in a vector towards the player in commit ([1d35dcc](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/1d35dcc322bd169ff09c5ad752b4cad1d354580c)). I used this as a starting point for all of the other enemy types.

Cory added sprites to the enemies over several commits:
Melee enemy sprite in [31d6461](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/31d6461f6f75dad8cec982995c4c6ea3f92e025e).

Summoner, Minion, and Ranged enemy sprites and balancing of minions in [571833c](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/571833cddf762e7a97ea43ba4a13a04972f2d31d).

Melee Boss sprite in [bf4e6e2](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/bf4e6e2ea162eff3f471088a164b061c21ff3748).

Ranged Boss sprite in [0dc0883](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/0dc0883cc178fff60351634c8284b5bbad58a2d8).

Josh helped with conveying the urgency and clarity of bosses:
[Boss Telegraphing](https://github.com/CoryPham05/The-Sounds-Of-Purgatory#boss-telegraphing)

Sorry if I missed any of the teammates who did anything to the enemies/bosses. Let me know and I will credit you appropriately.

---

### Claim 1: Interaction Design - Mastered

**GitHub Username: Etnwong**   
**Relevant Game System(s): Enemy & Boss movements/logic, Dash Mechanics, Playtest** 

#### Claim 
I am claiming Mastered in Interaction Design for the interactions between the enemies and bosses. The variations in enemy types allowed for the player to change their interactions between the different enemy types they encountered which includes how they move, the element of suprise, and cards they wanted to choose to balance their playstyle. 

#### Implementation / Technical Approach
I implemented several mechanics which are intended to make combat somewhat more understandable and responsive through enemy's movements, timing, visual feedback, and behavior. One of the most important parts of the game was the relationship between the enemies and the music. The M's lunge, R's shoot, and S's summon all synchronize with the beat system. 

I also implemented the different states of the bosses and their attacks:
* Melee Boss - Uses `APPROACH`, `STRAFE`, `LUNGE_WINDUP`, `LUNGE`, `LUNGE_RECOVERY`, `SLAM_WINDUP`, and `SLAM_RECOVERY`. Code can be found in [`melee_boss.gd`_L71-124](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/aae9c41ef7c37f78835170adb5f974b9c6e76646/the-sounds-of-purgatory/scripts/Enemies/Bosses/melee_boss.gd#L71-L124).
* Ranged Boss - Uses `APPROACH`, `STRAFE`, `TELEGRAPH`, `RAPID_FIRE`, and `RECOVERY`. Code can be found in [`ranged_boss.gd`_L67-96](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/aae9c41ef7c37f78835170adb5f974b9c6e76646/the-sounds-of-purgatory/scripts/Enemies/Bosses/ranged_boss.gd#L67-L96).
  - The `TELEGRAPH` can be split into fan attacks and radial attacks. Code can be found in [`ranged_boss.gd`_L126-144](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/aae9c41ef7c37f78835170adb5f974b9c6e76646/the-sounds-of-purgatory/scripts/Enemies/Bosses/ranged_boss.gd#L126-L144).

The RB's rapid fire attack was adjusted so that it [continuously aims towards the player's current position](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/aae9c41ef7c37f78835170adb5f974b9c6e76646/the-sounds-of-purgatory/scripts/Enemies/Bosses/ranged_boss.gd#L147-L174) instead of initially just firing in a line. I also added separate inspector values for the each of the RB's attacks for [projectile speed and damage](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/aae9c41ef7c37f78835170adb5f974b9c6e76646/the-sounds-of-purgatory/scripts/Enemies/Bosses/ranged_boss.gd#L13-L17), allowing for a change in projectile speed and lower damage for the rapid fire and an acceleration mechanic for the fan and radial attacks. 

Other interaction and feedback features include:
* Initial player [dash mechanics](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/72741e8fb1cf49d7040161baf80ac251ff6bc3b1/the-sounds-of-purgatory/scripts/player.gd) with a cooldown and dash trail.
* Initial [enemy attack feedback](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/72741e8fb1cf49d7040161baf80ac251ff6bc3b1#diff-a318840b7cbe05388f804c336015d9855499515072b28b31020b971b0dcd4699R136-R146) through sprite flashing. (When the enemy is about to dash, not when the enemy is hit. [That](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/546a240265b0b24db184f58155457501be0a7d3c#diff-a318840b7cbe05388f804c336015d9855499515072b28b31020b971b0dcd4699R45) is done by Cory)

#### Reasoning/Iterations
I made these decisions because I wanted to provide the player with an opportunity to move faster than the enemies in a certain way instead of their normal movement speed being faster.I walso wanted the player to be able to react to the environment and be aware of what they are doing or what is *going* to happen. The music synchronization gives the player a rhythm that they can learn, and once understood, allows for the player to predict enemy actions instead of guessing what is going to happen. The bosses also follow the music beat mechanic, and it is important that the bosses attacks/actions intentionally *look* difficult, but can be predicatable/learned because I don't want players to suddenly die or have no time to react appropriately (part of game balancing). 

I wanted the bosses to be especially punishing for not utilizing the dash mechanics and following the music element, but several playtesters have verbally disagreed with the idea, initially discouraging me. However, I managed to bring some part of this idea in. I had initially made the ranged boss' rapid fire shoot in a straight line, but it was too easy to dodge because you could just... move a little bit over. But if the RB tracked where the player was, it would force the player to either move continuously, or be punished for minimizing the movement. This was changed so each projectile aims towards the player's current position. Additionally, each projectile was fairly slow, so it also ended up being really easy to dodge.

#### Testing/Evaluations

It was obvious that if each projectile did 10dmg and the player only had 100hp, the player would almost certainly die if they got hit in a rapid succession. So I nerfed the dmg from `10` to `2`, but the projectile speed felt like it should be faster if it dealt less damage, and that is what I also changed in commit [40e5dba](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/40e5dba28fa1d4b34ddef498c090a2939e7e8ab6#diff-2ced3213ed89b667b8160c261af7e6ad990ddfc4d3ecb30df14fd958c0928c94R21-R22). This was a change such that it wouldn't affect the projectile of R, but RB's rapid fire would be different. 

After several more rounds of playtesting, one playtester told  me that the projectiles of RB could [speed up](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/023b159a080fe9c4b95b4e63b3c7aeda9286732b) because the player could just move back until they could safely weave between the projectiles (or just keep moving away). I liked the idea since it made running away from RB a bit more punishing and forced the player to find a good distance to go between the projectiles, but stay somewhat close to RB so they won't be punished for the projectile's speed acceleration. 

The decisions to change the bosses and their specifics in attacks help convey the challenge that the player has to face and hopefully be aware of the patterns that start to form during combat and make decisions appropriately. 

#### Your Contribution 
I added the support for enemies to be able to be tweaked slightly for a brand new enemy with the addition of [`enemies.gd`](the-sounds-of-purgatory/scripts/enemy.gd) after Aiden's [initial iteration](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/1d35dcc322bd169ff09c5ad752b4cad1d354580c#diff-a318840b7cbe05388f804c336015d9855499515072b28b31020b971b0dcd4699R1-R39). Each of the bosses also made for a change in the normalized waves and gave the players something to look forwards to. It allowed for others to build on and provide more "juice" and feedback for the player, such as changes in sprites for attacking, warnings, and ultimately, the card upgrade system for leveling up after defeating enemies. 

---

### Claim 2: Versioning and Team Development - Mastered 

**GitHub Username: Etnwong**   
**Relevant Game System(s): Team Communication, Versioning/Changelogs** 

#### Claim 
I am claiming Mastery in Versioning and Team Development for clearly conveying information to the team. Providing clear `Changelogs` (See Changlogs in [ethan_evidence](Comptency_Claims_Picture_Evidence/ethan_evidence) or below in [`Supporting Evidence`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory#supporting-evidence-6)) allowed for versioning and tracking between what I have done. Additionally, I had gotten help from the others on the team to either debug, or test my PR. 

#### Implementation / Technical Approach
This is of course, a team project, so development involved working with fellow group members to have different features implemented. Discord was our primary form of communication where we did voice chats and text messages. Our secondary form of communication was in person after the lectures/discussions to go over what needs to be done or thoughts that were jarring to say the least. Implementing different features and small changes would easily get lost, so I  provided changelogs that had a description of what I had added/changed. As for team development, it was crucial to communicate anything including ideas, thoughts, and feedback. Check the supporting evidence below for proof.

#### Reasoning/Development/Iteration (??? I am not sure what to put here)

There were several instances where if communication was not effectively established, then groupmates would have been working on the same things (or have something override/conflict). This required being able to let the team know clearly what you were working on and checking if the merged projects from separate branches were [safe to work on](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Safe%20to%20Work%20on.png). 

Since the features of the enemy and beat mechanics relied on each other, it was scary to merge branches onto main, and often required making sure that it was safe and you had a copy of the previous version just in case somthing went wrong. It was especially terrifying if you worked on main, and was crucial to let others know not to pull a version where something was broken. 

#### Results/Evaluation
Overall, the team did a good job with communication ~~right?~~ and making sure that integration went smoothly (for the most part), putting comments wherever needed and letting others know what features/functions they were working on. 

#### Your Contributions
Noting specific changelogs for whatever I did and communication between groupmates to make sure that we won't override the other or suggest waiting until someone finishes with something. 

#### Supporting Evidence 
<!-- God damn that's a lot of stuff... Hey why are you here??? -->
* [Initial Thoughts](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Initial%20Thoughts.png) - How I felt about the game state and making a call for starting.
* [Initial Thoughts Response](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Initial%20Thoughts%20Response.png) - Response gotten about the state and ramp up by Cory. 
* [Initial Thoughts Response RESPONSE](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Initial%20Thoughts%20Response%20Response.png) - My response to the above. 
* [Changelog #1](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Changelog%20%231.png)
* [Changelog #2](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Changelog%20%232.png)
* [Changelog #3](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Changelog%20%233.png)
* [Changelog #4](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Changelog%20%234.png) 
* [Add Juice!](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/JUICE.png) - A simple feedback about making the stimulation more prevalent. 
* [Jed Solves R Not Despawning](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Jed%20Solves%20R%20Not%20Despawning.png)
* [Jed Solves More Bugs!](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Jed%20Solves%20More%20Bugs!.png) - Jed solves the summoner/player bug and catching me forgetting to put the hazard scene in the inspector.
* [Rearrangements of files](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Rearrangements.png) - Quick text about how I organized some folders if anybody needed to reference it. 
* [Heart Notification](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Team%20Development.png) - Quick text about how I implemented the heart collection mechanic since it was a way to end the game. 
* [Example of todo list](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Todo.png)
* [Wave Progression Idea Facilitation](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Wave%20Idea%20Facilitations.png) - A conversation clearing up how the wave progression is going to work. 
* [Safe to Work on](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Safe%20to%20Work%20on.png) - Confirmation that the branch is safe to work on after I accidentally put the entire folder in some other folder causing duplicates. 

---

### Claim 3: Code Standards and Review - Developed

**GitHub Username: Etnwong**   
**Relevant Game System(s): Organization, Copying of Basic Functionalites** 

#### Claim 
I am claiming Developed for Code Standards and Review for organizing some of the codes into files so it was easier to find which scripts corresponded to which mechanic/element of the game. I kept the scripts under scripts folders and scenes in the scenes folders, with each folder having sub-folders named enemies/Enemies and sub-sub-folders named bosses/Bosses making it easy to track where the mechanics of the AI were. 

#### Implementation/Technical Approach
I organized the enemy system such that the shared functionality could be handled by a parent class while inidivdual enemy types could implement their own behavior if/when needed.

The main example of this is `enemy.gd`, which provided the shared functionalities like:
* Health and Damage Handling
* Enemy Death 
* Damage Popups
* Hit Flashing
* Player references
* Contact Damage
* Physics Processing
* Beat Signal Connections

Do note that I am not saying I implemented all of these, I'm just noting that the `enemy.gd` has to handle this type of information to pass onto other types. Specific enemy scripts would extend this parent class, and then implement their own AI. 

When looking at `enemy.gd` initially, it had the movements and attack in it. But knowing that there would later be more enemy types later prompted me to move M specific functions out into their own script so one script was not managing *ALL* of the enemies. (Commit: [baa2b5f](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/baa2b5f3ceb5d0a4ed3f0d2682919ab43fe267b6)). I also used separate scripts for MB and RB so that their attack state machines and projectile patterns would not be needed to be put in a massive enemy script and cause a headache for me.

Other examples of code organization:
* Making a folder in `scripts` named `Enemies` which includes the `Bosses` folder
  - The enemy file contains base class `enemy.gd`, `melee_enemy.gd`, `ranged_enemy.gd`, `summoner_enemy.gd`, `minion_enemy.gd`, and `enemy_projectile.gd`
* Making a folder in `scenes` named `enemies` which also includes the `bosses` folder


#### Reasoning/Iterations(?)
I organized the code initially because I wanted to avoid putting every enemy behavior into one script (that's really bad if you do). If all the enemy behavior was inside of enemy.gd, the script would become exponentially difficult to maintain because there would be multiple enemy types that a single script had to manage.

Using inheritance allows the shared [enemy functionality](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/Enemies/enemy.gd) to remain in one place, while individual enemy scripts handle their own specific behavior. For example, RB and MB both need health, damage handling, and death behaviors, but they have different attack logics. Separating them into their own scripts and clearly labeling them made it easy to modify one enemy type without unintentionally changing the other.

The same idea could be applied to other scripts/scenes which could be important to find if a group member needed to change something. 


#### Evaluation/Results
The enemy system is divided into shared functionality, and specialized behaviors, which makes script-keeping (is that a word) easier to understand and also allows for individual enemy types to be modified without requireing every enemy to use the same AI. 


#### Your Contributions
Organizing files as needed and making sure that `enemy.gd` was working so other files can safely rely on it as a parent class. 

#### Supporting Evidence
* [Dash Clarification](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Feedback%20%26%20Dash%20Clarification.png) - Me understanding how the dash works after it was revamped. 
* [Opportunity for more indications of the perfect/good/bad system](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Feedback%20for%20Josh%20%233%20(Accidental%20Discovery).png) - Me accidentally providing feedback about being unable to tell when you got a perfect, which leads to the projectiles changing colors in later iterations.
* [Rearrangements of files](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Rearrangements.png)

---

### Claim 4: Debugging and Testing - Mastered

**GitHub Username: Etnwong**   
**Relevant Game System(s): Debugging, Playtesting, Feedbacks from Others, Balances on Enemies/Bosses/Player** 

#### Claim 
I am claiming mastered for Debugging and Testing for finding bugs and changes that needed to be made to enemy logic. Playtesters were able to provide feedback on the game state in a google form that I shared whenever I asked people to playtest the game. I used that feedback to make tweaks to the difficulty of the game as a whole. 

#### Implementation/Technical Approach
I came in to this project knowing that debugging and playtesting was going to be a close call towards the due date because we needed to polish everything to an acceptable standard. I also knew that debugging would be a huge block for me at least because I was still learning. Look above at `Sub Role: Gameplay Testing` for more specifics

All throughout development, I encountered and investigated problems including enemy AI jank, projectile behaviors not acting as intended, balancing of boss attacks, and scene intergrations. 

Some examples include:
* Summoner "spawning" player.
  - The player would teleport where a summoner tried to spawn minions
* Projectiles not behaving as intended
  - Had projectile scenes not matching the expected PackedScene type
  - Had projectiles going the wrong direction at some point
* Game Bypass
  - Professor McCoy found a major bug in our game.
  - I had quickly implemented a heart collection mechanic to provide an ending to our game, however for some reason, leveling up twice after defeating a boss would reward the player with "both" parts of the heart instead of only half of it. This allowed them to end the game prematurely.
    - I believe Cory fixed this in [8aa3bed](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/8aa3bedb9778d9f8a55c000040937ee7989dd9e7). 
* Bosses
  - RB at some point in my development would stay stuck in it's `APPROACH` stage
  - Had to balance the speed and attacks of the bosses
  - Had to figure out RB's projectile angle spread. Too small and the projectiles were basically unavoidable, too big, and the player could consider the threat negligible.
* Unfamiliarity
  - Having never coded in Godot before required me to learn how to code in gdscript.
  - Still trying to get used to github. This is the first quarter where I've had to consistently use it.

#### Testing/Reasonings
When playtesting, I wanted to try and understand the problem instead of going in blind. For example, testing the movement speed of MB gave me an understanding that it had to be faster than the player, otherwise they could just keep moving away. Changing the speed to be faster than the player allowed for the boss to keep up initially. Later, this was changed to be faster the further way the boss was from the player by Cory in [8aa3bed](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/8aa3bedb9778d9f8a55c000040937ee7989dd9e7). 

Another example was the [summoner "spawning" the player](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Jed%20Solves%20More%20Bugs!.png). This was a bug that took a long time for me to fix, and I only understood after Jed found out and explained it to me. 

#### Results/Evaluations
There are lot more bugs that I eventually squashed, but the two above examples are pretty good as for why debugging and playtesting is important (at least to me). Debugging is something that a lot of programmers will deal with, and having more brains allows for a solution to either be sovled faster, or for a unique work-around. Gameplay testing is definetly something that needs to be addressed fairly early on because there are a lot of variables that a developer can change for balancing something. It is also important to get others to playtest a game because you may not think of something that another person may think of in a way to break the game. The more playtesters you have, the more brainpower you have for trying to stress-test the game.

As long as you have people to play the game and see if it works, then you have a very basic playtest occuring. But the more people you have and more creative playtesters are, you will inevitable find bugs. Another difficult part of playtesting is finding the cutoff of where the game's difficult is actually hard, or it is a skill issue by the players. We've had mixed options on the game; some people think that it is too easy and needs more enemies and more enemy projectiles. Others say that the game is too hard, and the speed of the enemies need to be lowered, however, a lot of people that we've talked to say that the game is in a good state between starting easy and the bosses being more difficult (and more fun!) The result of debugging and playtesting is a game in the sense of enemy AI is where the enemy and boss systems work consistently and closer to the intended designs where it is a balance point between difficulty and understandability. 

#### Your Contributions
See [`Supporting Evidence`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory#supporting-evidence-8) below. 


#### Supporting Evidence
* [Feedback for Josh #1](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Feedback%20for%20Josh%20%231.png) - My feedback after trying Josh's [commit 0d11290](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/0d11290e5db931be7ab72ba34d3e521f492dbcf1)
* [Feedback for Josh #2 / Discovery of possible Player Feedback](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Feedback%20for%20Josh%20%232.png)
* [Roommate Feedback](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Roommate%20as%20Playtester.png) - Feedback I got from my roommate in an earlier iteration of the game state which led to a version where there was a delay after the cards shows up.
* [Bugs that I eventually got through](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/Some%20Bugs%20I%20Discovered.png) - List of bugs that I knew I had to go through and get help from others. 
* [Google Form Initial Thoughts](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/GF%20Initial%20Thoughts.png)
* [Google Form Replayability Rating](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/GF%20replayability.png)
* [Google Form Bugs Found](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/GF%20Bugs%20Found.png)
* [Google Form Potential Balancing Changes](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/GF%20Balancing%20Changes.png)
* [Google Form Potential Additions to the Game](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/ethan_evidence/GF%20Potential%20Additions.png)

---

## Member: Aiden Xie (GitHub: [2Luxuria / 2luxuria86], Email: jxie@ucdavis.edu)

### Main Role: Movement & Physics

As the team's Movement and Physics programmer, I implemented the foundational basic player movements, collision boundaries, and dash physics in [`player.gd` L91-L162](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/player.gd#L91-L162) and [`tutorial.gd` L57-L62](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L57-L62) ([PR #1](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/1)). My goal was to make sure the character felt responsive during the bullet-hell / bullet heaven combat while combining the movement mechanics with the game's beat matching system.

#### Core Movement & Collision 

I implemented the character controller on Godot's `CharacterBody2D` using directional input vectors (`move_left`, `move_right`, `move_up`, `move_down`) originally multiplied by `PlayerStats.player_speed` ([`player.gd` L91-L93](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/player.gd#L91-L93), [`L157-L160`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/player.gd#L157-L160)). Using `move_and_slide()` alongside physics layers (`Player` on Layer 1, `Enemies` on Layer 2, `PlayerProjectiles` on Layer 3, [`project.godot` L96-L100](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/project.godot#L96-L100)) made sure of smooth sliding against obstacles and enemy hitboxes without being caught, however it got changed to another mechanic that made more sense later on. These changes still served as a baseline.

#### Rhythm Sync Dash
To tie movement directly into the rhythm loop, I implemented the dash mechanic into the tutorial to check for player timing using `TimingJudge.evaluate()` at a specific time that `dash` (`Space`) is pressed

### Sub-Role: Player Onboarding & Tutorial Design

As outlined in our initial plan, bullet-hell / heaven survival games with rhythm and deck building mechanics can overwhelm new players if it is their first time experiencing wave style combat. I designed and built an interactive narrative tutorial (`scenes/ui/tutorial.tscn`, [`tutorial.gd` L1-L161](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L1-L161), [PR #24](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/24), [PR #32](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/32)) and title screen flow (`scenes/ui/title_screen.tscn`, [`title_screen.gd` L1-L52](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/title_screen.gd#L1-L52), [PR #13](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/13)) to onboard players cleanly.

#### Narrative 4 Step Tutorial Onboarding

Rather than presenting a wall of text to teach the player, I structured the tutorial as a progressive, interactive prologue connected with the *The Sounds of Purgatory*'s story (the fallen musician awakening in Purgatory and surviving waves for rebirth, [`tutorial.gd` L122-L150](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L122-L150)):
1. **Prologue: Awakening in Purgatory (Movement):** Requires the player to move `500 px` with `WASD` to learn movement controls ([`tutorial.gd` L57-L62](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L57-L62)).
2. **I. Tune your Instrument (On-Beat Shooting):** Requires making `5` on-beat shots (`PERFECT` or `GOOD`), teaching the on beat and one shot mechanics ([`tutorial.gd` L69-L76](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L69-L76)).
3. **II. Dash with Tempo (Rhythm Dash):** Requires making `3` on-beat dashes with `WASD + Space`, demonstrating longer dashes and cooldown refunds on `PERFECT` timing ([`tutorial.gd` L78-L86](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L78-L86)).
4. **III. Banish the Lost Soul (Combat Test):** Spawns a `MeleeEnemy` instance (`collision_damage` and `lunge_speed` zeroed to avoid tutorial death) so the player can practice aiming and defeating an enemy on the beat before entering `main.tscn` ([`tutorial.gd` L88-L106](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L88-L106)).

#### First Time Tutorial & Skip Feature

To give the player more control, I implemented state tracking using Godot's `ConfigFile` (`user://save_data.cfg`, [`title_screen.gd` L34-L45](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/title_screen.gd#L34-L45), [`tutorial.gd` L152-L161](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L152-L161)). Clicking **Play** on the Title Screen automatically launches the narrative tutorial on a player's first session. Once the player finishes Step 4 or clicks **Skip Tutorial >>**, `tutorial_done = true` is saved to disk and IndexedDB web, making subsequent **Play** clicks directly into `main.tscn` while changing the Title Screen's secondary button to **Replay Tutorial** ([`title_screen.gd` L19-L22](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/title_screen.gd#L19-L22)).

### Contributions outside of roles.

#### Title Screen Procedural Backdrop & Pause Menu

- **Procedural Title Screen:** Replaced the black title screen background (`scenes/ui/title_screen.tscn`, [`title_screen.gd` L27-L32](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/title_screen.gd#L27-L32)) with a `SubViewportContainer` displaying Joshua's custom procedural environment  (`environment_material.tres`), smoothly panning across the map behind a dark overlay so the title remains readable while seeing Purgatory's atmosphere.
- **Pause Menu & Web Fullscreen:** Implemented the pause overlay ([`pause_menu.gd` L1-L31](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/pause_menu.gd#L1-L31)) on a `CanvasLayer` with `PROCESS_MODE_ALWAYS` so players can pause midwave. After observing that pressing `Esc` on itch.io webs also caused browsers to exit fullscreen, I added additional keybind `P` as a secondary `pause` input in [`project.godot` L80-L85](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/project.godot#L80-L85).

### Joint contributions.

#### Tutorial System

I built the tutorial flow and UI, then combined it directly with the team's core gameplay and scenes by syncing `Conductor.start_music()` and `Conductor.stop_music()` (Jed, [`tutorial.gd` L34-L35](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L34-L35), [`L159-L160`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L159-L160)), connecting `Player.shot_fired` and `Player.dashed` signals to `TimingIndicator` bursts (Jed & Joshua, [`tutorial.gd` L39-L49](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L39-L49)), and spawning a modified `MeleeEnemy` (Ethan & Cory, [`tutorial.gd` L88-L103](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L88-L103)) for the final combat step.

---

### Claim 1: Versioning and Team Development - Mastered 

**GitHub Username:** 2Luxuria 

**Relevant Game System(s):** Team Git workflow, feature branching, pull requests, and merges

#### Claim
I am claiming Mastered in Versioning and Team Development for coordinating feature development across branches, implementing systems like UI, player physics, rhythm, and enemy scenes without breaking `main`, and maintaining communication with teammates during feature merges, playtest, and next steps. 

#### Technical Approach
Working in a 6 person team repository can cause issues such as  merge conflicts, so I structured my code around smaller feature branches and made sure to create pull requests for each implementation in case we needed to revert anything. 

1. **Feature Branches:** Developed important features (player movement/dash, title screen, pause menu, and narrative tutorial) on dedicated branches rather than committing directly to `main`. 
2. Instead of editing my teammates' core scripts (`conductor.gd`, `timing_indicator.gd`, or `melee_enemy.gd`) to support the tutorial and menus, I connected to their existing signals (`player.shot_fired`, `player.dashed`, `enemy.enemy_death`) and autoloads (`Conductor`, `PlayerStats`) ([`tutorial.gd` L34-L49](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L34-L49), [`L102`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L102)). This prevented merge conflicts while teammates were simultaneously working on boss AI and timing windows. 
3. Coordinated with teammates on Discord. For example, deciding on who works on what feature like an interactive tutorial which I took up ([Discord task coordination](Comptency_Claims_Picture_Evidence/aiden_evidence/Screenshot%202026-12-11%20045428.png), [player controller & camera coordination](Comptency_Claims_Picture_Evidence/aiden_evidence/Screenshot%202026-12-11%20065125.png), [title screen & pause update](Comptency_Claims_Picture_Evidence/aiden_evidence/Screenshot%202026-12-11%20065052.png)).

#### Development and Iteration
In the beginning, editing shared scenes like `main.tscn` alongside teammates created merge conflicts. By making the Title Screen (`title_screen.tscn`), Pause Menu (`pause_menu.tscn`), and Tutorial (`tutorial.tscn`) into different scenes ([`title_screen.gd` L5-L6](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/title_screen.gd#L5-L6), [`pause_menu.gd` L3](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/pause_menu.gd#L3), [`tutorial.gd` L5](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L5)), teammates could iterate on `main.tscn`, boss behavior, and card upgrades at the same time while I built and tested the menu and onboarding independently. 

#### Testing and Evaluation 
Before pushing or merging feature branches, I double checked if there were bugs in Godot to make sure there was nothing broken. All of my merges did not have conflicts and didn’t require much review to be approved since all the implemented features were in its own scene. Having code reviews definitely could have helped in the case that there are duplicate implementations or bugs.

#### Your Contribution 
I created feature commits, branches, and pull requests for player movement/dash, title screen, pause menu, tutorial, and coordinated merges. There are descriptions of each of my implementations in the pull requests. AI was useful for addressing bugs and guiding me on the correct approach to implement a feature.

#### Supporting Evidence
- [`PR #1: Implement horde survival base mechanics`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/1) - Initial player controller and movement implementation.
- [`PR #13: Add Title Screen and Pause Menu UI`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/13) - Separate Title Screen and Pause Menu scenes decoupled from `main.tscn`.
- [`PR #24: Narrative tutorial`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/24) - Initial 4-step interactive tutorial scene and script.
- [`PR #32: Narrative tutorial`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/32) - Synced tutorial with `Conductor`, `TimingIndicator`, and `MeleeEnemy`.
- [`title_screen.gd` L14-L48](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/title_screen.gd#L14-L48) & [`tutorial.gd` L30-L53](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L30-L53)
- [Player controller and camera coordination](Comptency_Claims_Picture_Evidence/aiden_evidence/Screenshot%202026-12-11%20065125.png) - Discord coordination on taking ownership of player controller and camera setup.
- [Title screen and pause menu async update](Comptency_Claims_Picture_Evidence/aiden_evidence/Screenshot%202026-12-11%20065052.png) - Status update on Discord when implementing title screen and pause menu.
- [Interactive narrative tutorial coordination](Comptency_Claims_Picture_Evidence/aiden_evidence/Screenshot%202026-12-11%20045428.png) - Discord discussion dividing tasks so I could build the interactive narrative tutorial while teammates handled wave manager and boss work.

### Claim 2: Debugging and Testing - Mastered 

**GitHub Username:** 2Luxuria

**Relevant Game System(s):** Player movement/dash state machine (`player.gd`), tutorial combat/timing synchronization (`tutorial.gd`), and web build pause/fullscreen input handling (`pause_menu.gd`). 

#### Claim 
I am claiming Mastered in Debugging and Testing for figuring out state transition, and web input bugs across our player controller, tutorial scene, and itch.io web, using state checks, and test scenarios to double check fixes. 

#### Technical Approach 
When debugging physics and UI in Godot, I focused on state transitions by itself and found edge cases: 

1. **Tutorial System Desynchronization:** At the start of coding the tutorial, I used an independent BPM timer and angle based hit checks, which was out of sync with FMOD's time and ignored `PlayerStats` timing windows. Rather than tuning the numbers, I changed `tutorial.gd` to sync to `Conductor.start_music()`, `player.shot_fired`, and `player.dashed` ([`tutorial.gd` L34-L49](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L34-L49)), and tested with a new `user://save_data.cfg` state to check for progress across the 4 steps of the tutorial ([`tutorial.gd` L57-L86](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L57-L86)). 
2. **Web Fullscreen & Pause:** On the itch.io, pressing `Esc` exited the browser fullscreen while also toggling pause. I recreated the behavior in the website, and verified that the input created issues. I then added `P` as a second pause binding ([`pause_menu.gd` L15-L18](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/pause_menu.gd#L15-L18), [`project.godot` L80-L85](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/project.godot#L80-L85)).
3. There were also many occasions where there were singular letter errors between the nodes and code, causing functions to not work properly which I learned to fix ([`tutorial.gd` L22-L28](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L22-L28), [`pause_menu.gd` L5-L7](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/pause_menu.gd#L5-L7)).

#### Development and Iteration 
**Enemy testing in tutorial:** Spawning a `MeleeEnemy` in Step 4 initially allowed the enemy to lunge and damage the player while they were reading instructions. By changing `collision_damage = 0.0`, `lunge_speed = 0.0`, and `speed = 45.0` on the tutorial instance ([`tutorial.gd` L93-L98](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L93-L98)), players can safely test and learn the combat without having to worry about dying in the tutorial. 

#### Testing and Evaluation 
I verified each fix with test cases before merging:
- **Reset Test:** Deleted `user://save_data.cfg` in Godot's user data folder, confirmed `Play` launched `tutorial.tscn` on first launch, tested both full completion and `Skip Tutorial >>`, and confirmed subsequent `Play` clicks passed the tutorial straight into `main.tscn` ([`title_screen.gd` L34-L45](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/title_screen.gd#L34-L45), [`tutorial.gd` L152-L161](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L152-L161)). 
- **Dash Timing Matrix:** Tested `PERFECT`, `GOOD`, and `MISS` dashes to confirm `PERFECT` refunded cooldown (`0.01s`) while `GOOD` and `MISS` enforced `dash_cooldown * PlayerStats.dash_cooldown_mult` with distinct trail colors and durations ([`player.gd` L95-L135](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/player.gd#L95-L135)). 
- **Web:** Tested pause with `P` and confirmed the test paused without exiting fullscreen ([`pause_menu.gd` L15-L23](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/pause_menu.gd#L15-L23), [`project.godot` L80-L85](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/project.godot#L80-L85))

#### Your Contribution 
I wrote the basic player physics/dash logic, tutorial tests, and pause menu input handling. 

#### Supporting Evidence 
- [`PR #24: Narrative tutorial`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/24) & [`PR #32: Narrative tutorial`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/32) - Tutorial state fixes, `MeleeEnemy` safety overrides, and `P` pause keybind.
- [`tutorial.gd` L88-L106](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L88-L106) - Synced 4 step onboarding test connected to `Conductor`, `Player` signals, and safe `MeleeEnemy`.
- [`pause_menu.gd` L15-L23](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/pause_menu.gd#L15-L23) & [`project.godot` L80-L85](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/project.godot#L80-L85) - `P` key binding and input handling.
- [`player.gd` L95-L135](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/player.gd#L95-L135) - Dash timing state transitions and cooldown verification.


### Claim 3: Code Standards and Review - Developed 

**GitHub Username:** 2Luxuria

**Relevant Game System(s):** Player controller (`player.gd`), UI scripts, narrative, and tutorial function (`title_screen.gd`, `pause_menu.gd`, `tutorial.gd`). 

#### Claim 
I am claiming Developed in Code Standards and Review for following Godot conventions like the typing, snake case, and enums. I’ve also changed code to eliminate duplicates.

#### Technical Approach 
Across the scripts that I wrote, I followed the Godot style implementation and naming conventions:

- **Typing:** Used type annotations on variables, parameters, and return types (`func completed_tutorial() -> bool` in [`title_screen.gd` L34-L38](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/title_screen.gd#L34-L38), `var current_step: Step` in [`tutorial.gd` L16](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L16), `signal dashed(grade: TimingJudge.TimingGrade)` in [`player.gd` L10](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/player.gd#L10)) to catch type mismatches.

- **Enums readability:** Used named `enum` states (`enum Step { MOVE, SHOOT_ON_BEAT, DASH_ON_BEAT, BANISH_ENEMY, COMPLETE }` in [`tutorial.gd` L8-L14](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L8-L14)) and exposed tuning constants through `@export` (`dash_speed`, `dash_duration`, `dash_cooldown` in [`player.gd` L17-L19](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/player.gd#L17-L19); `pan_speed`, `main_scene_path` in [`title_screen.gd` L5-L7](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/title_screen.gd#L5-L7)) so teammates could change parameters in the Inspector without modifying code. 

- **Duplication:** When upgrading `tutorial.gd` from an initial base, I replaced duplicated timing calculations and custom UI bars with syncing to the team's shared `TimingJudge.TimingGrade` enum and `TimingIndicator` node, making the rhythm functions more connected and less confusing ([`tutorial.gd` L39-L49](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L39-L49), [`L69-L86`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L69-L86)).

 #### Development and Iteration 
During iteration on `player.gd` and `tutorial.gd`, I cleaned up early shortcuts in the beginning code, such as replacing hardcoded scenes with `@export_file("*.tscn")` ([`title_screen.gd` L5-L6](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/title_screen.gd#L5-L6), [`pause_menu.gd` L3](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/pause_menu.gd#L3), [`tutorial.gd` L5](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L5)), getting savefiles writes into `tutorial_done()` ([`tutorial.gd` L152-L155](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L152-L155)), and separating UI updates `update_step_ui()` from input ([`tutorial.gd` L64-L67](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L64-L67), [`L122-L150`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L122-L150)).

#### Testing and Evaluation 
After each change, I ran through the full player movement, dash, pause, and tutorial moves to confirm gameplay behavior is same but cleaner

#### Your Contribution 
I wrote and changed `player.gd`, `title_screen.gd`, `pause_menu.gd`, and `tutorial.gd` following Godot standards. 

#### Supporting Evidence 

- [`PR #13: Add Title Screen and Pause Menu UI`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/13) & [`PR #32: Narrative tutorial`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/32) - Chnaged UI and tutorial scripts to fit Godot style standards.
- [`player.gd` L9-L36](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/player.gd#L9-L36) - Typed signals and `@export` movement/dash tuning parameters.
- [`tutorial.gd` L8-L16](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L8-L16), [`L122-L155`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L122-L155) - `Step` enum, typed signals, `update_step_ui()`, and `tutorial_done()`.
- [`title_screen.gd` L5-L45](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/title_screen.gd#L5-L45) - Typed helper functions (`completed_tutorial() -> bool`) and `@export_file` scene paths.
- [`pause_menu.gd` L3-L31](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/pause_menu.gd#L3-L31) - Clean `@export_file` scene and `snake_case` naming.

### Claim 4: Evaluation and Iteration - Developed

**GitHub Username:** 2Luxuria

**Relevant Game System(s):** Interactive tutorial (`tutorial.tscn` / `tutorial.gd`), Title Screen onboarding flow (`title_screen.gd`), and web pause input (`pause_menu.gd`, `project.godot`).

#### Claim
I am claiming Developed in Evaluation and Iteration for observing playtest and teammate feedback on the tutorial and web, identifying interaction issues, and revising the onboarding and controls in response.

#### Technical Approach
During our December 7th playtesting session and team testing on the itch.io web, several interaction issues stood out:
1. **Tutorial End Button & Story Context:** Teammates noted that the button to finish the tutorial was too small (`Make tutorial end button bigger`), and players needed clearer context on the musician's story while learning the mechanics ([`tutorial.gd` L122-L150](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L122-L150)).
2. **First Gameplay:** Replaying the tutorial every boot slowed down returning players, so I added `user://save_data.cfg` to skip straight to `main.tscn` after having already played ([`title_screen.gd` L19-L22](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/title_screen.gd#L19-L22), [`L34-L45`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/title_screen.gd#L34-L45)).
3. **Web Fullscreen Conflict:** Itch.io, `Esc` exited browser fullscreen at the same time as pausing, so added `P` as a secondary `pause` keybind ([`project.godot` L80-L85](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/project.godot#L80-L85), [`pause_menu.gd` L15-L18](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/pause_menu.gd#L15-L18)).

#### Development and Iteration
In response to these observations, I increased `SkipButton` size and highlighted `"Enter Purgatory >>"` on `Step.COMPLETE` ([`tutorial.gd` L144-L150](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L144-L150)), made the Purgatory narrative across all 4 tutorial steps instead of a separate text, and added `P` to pause cleanly in fullscreen web mode.

#### Testing and Evaluation
I tested both a fresh save (`user://save_data.cfg` deleted) and returning runs to verify the tutorial progression, bigger completion button, and `P` pause behavior.

#### Your Contribution
I implemented the tutorial UI scaling, narrative text, `ConfigFile`, and `P` pause input.

#### Supporting Evidence
- [`PR #32: Narrative tutorial`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/32) - Final tutorial narrative, completion button updates, save, and `P` keybind.
- [`tutorial.gd` L122-L161](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/tutorial.gd#L122-L161) - Narrative step descriptions, highlighted `"Enter Purgatory >>"` button.
- [`title_screen.gd` L19-L45](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/title_screen.gd#L19-L45) - First time tutorial and `"Replay Tutorial"` toggle.

## Member: Jed Navarro (GitHub: [CaptainSpaceboy](https://github.com/CaptainSpaceboy), Email: jvnavarro@ucdavis.edu)

### Main Role: Systems & Tools Engineer

I developed a few of the core gameplay systems, namely: 

#### Music System

For the Music system, I used FMod as an audio middleware. The [conductor.gd](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Music%20%26%20Rhythm/conductor.gd) script, an Autoload, is the only script that is aware of FMod's existence. Other scripts can start / stop the music via [public functions](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Music%20%26%20Rhythm/conductor.gd#L14-L19), connect to the [beat_occurred signal](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Music%20%26%20Rhythm/conductor.gd#L39-L45) for easy creation of rhythm mechanics, and access song position data via [public functions](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Music%20%26%20Rhythm/conductor.gd#L21-L28).

While this feature wasn't used in the finished product, I also used FMod parameters to make an adaptive music system. Adding or removing instruments can be done in real time by changing the parameters for the eventEmitter within the conductor node.

<img width="357" height="230" alt="image" src="https://github.com/user-attachments/assets/2490245e-4e95-4c0f-8262-cbf83a6891ee" />


#### Rhythm system

I developed the back-end and skeleton of the front-end of the rhythm system. 

For the back-end, the timing judgements of any player action (currently both dashing and shooting) could be calculated via the RefCounted [timing_judge.gd](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Music%20%26%20Rhythm/timing_judge.gd) script. Furthermore, due to the use of the beat_occurred signal in the audio system, enemies could also easily be tuned to the rhythm system. For example, the melee enemy, after entering the windup state, only [dashes once they hear the next beat](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Enemies/melee_enemy.gd#L120-L123).

For the front end, I added a basic diamond closing in on the player to give a visual representation of the proper timing. The actual pulsing feedback on action was done by Joshua. See:
- ([`31d6461`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/31d6461f6f75dad8cec982995c4c6ea3f92e025e)). See Joshua's [Timing Feedback](#timing-feedback) for the additional sections
- [timing_indicator_beat.gd](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Music%20%26%20Rhythm/timing_indicator_beat.gd#L1-L34). Note: Additional polishing and bug fixes done by Joshua, see [Timing Feedback](#timing-feedback) and [this comment](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Music%20%26%20Rhythm/timing_indicator_beat.gd#L36)

#### The wave system

I developed a wave system using resources, allowing for easy customization of distribution of enemy types, spawn rates, and boss spawns in each wave. 
- [WaveManager](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/wave/wave_manager.gd). Note: [Some bugfixes](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/wave/wave_manager.gd#L93-L96) done by Joshua
- [Wave Resource](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/wave/wave.gd)
- [Subwave Resource](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/wave/subwave.gd)

Now, instead of hard-coding waves in main, another developer can add a wave type simply by making the corresponding resources. For example, [Wave 1-1](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/resources/wave/wave1/subwave1_1.tres) spawns ranged and summoner enemies each 3.5 seconds, with an 70% chance of the enemy being ranged and a 30% chance of the enemy being a summoner.

### Sub-Role: Music

I created the actual music using [Reaper](https://www.reaper.fm), using an assortment of free virtual instrument plugins and [SKY Keys](https://www.skystudiosplugins.com) instruments.

<img width="1412" height="581" alt="image" src="https://github.com/user-attachments/assets/076eaa38-3320-4fbf-a3b3-ee8c9ab0264d" />

Then, as stated previously, I used FMod as a middleware so Godot could easily track the beat, tempo, and timeline position of the music

<img width="1676" height="1225" alt="image" src="https://github.com/user-attachments/assets/dbd02de5-8ea9-4a7f-b111-bc666656b50f" />

### Contributions outside of roles:

Outside of my role, I drew the sprites for the melee enemy and boss, as well as added functionality for rhythm and pierce upgrades and drew sprites for them
**Enemies:**
- Melee Enemy: [Normal Sprite](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/assets/sprites/meleeEnemy/melee.png), [Windup Sprite](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/assets/sprites/meleeEnemy/meleeWindup.png)
- Boss: [Normal Sprite](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/assets/sprites/meleeBoss/melee_boss.png), [Circle Attack Sprite](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/assets/sprites/meleeBoss/melee_boss_circle_attack.png), [Lunge Sprite](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/assets/sprites/meleeBoss/melee_boss_lunge.png)

**Rhythm Upgrades:**

- Metronome: [Icon](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/assets/sprites/card_icons/metronome.png)
- Sharp: [Icon](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/assets/sprites/card_icons/sharp_accidental.png)

- Coding changes for these upgrades can be seen in PlayerStats.gd of commit [e1073e9](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/e1073e9d9c1fa110b9994bd872876366407ceabe#diff-1fa111a1337da823f11c6aef3dd99d78bdabb653fd8a675b6b56841570689dee). Or, the addition and corresponding updating logic of the highlighted variables [here](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/player_stats.gd#L35-L38) 

### Joint Contributions:

Besides the aforementioned updates Joshua performed on my code (thanks!), I also helped review and merge several branches, including the [card-system](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/11), Brian's [sfx-manager upgrades](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/17), and [Ethan's boss branch](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/22). I did not contribute anything in these branches, I simply verified the merges and reimplemented the main scene whenever merges broke it (quite often).

### Competency Claim 1: System Interrelations - Mastered

**GitHub Username: CaptainSpaceboy**   
**Relevant Game Systems: [WaveManager](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/wave/wave_manager.gd), [Conductor](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Music%20%26%20Rhythm/conductor.gd)**  

#### Claim

Implemented rhythm and wave systems in a way that made iterating and adding new dependent systems simple and untangled. Used signal-up call-down for system communication

#### Technical Approach

- Gameplay Considerations: The rhythm system must be very responsive. Too many delays, not having a single source of truth, or other offsets can make the game unplayable. In addition, waves need to be varied in some way to make gameplay intersting
- Technical Considerations: I knew the rhythm system had to be easy to understand and subscribe to for other contributors, as while I used FMod to help make the system, I knew FMod is a non-standard Godot addon. Thus, making sure other scripts did not need to know of FMod's existence was a priority
- I used the Singleton design pattern for both the Conductor system (autoload) and the WaveManager system (not an autoload, but still technically a Singleton)
- I chose a Singleton design pattern for the Conductor because rhythm games necessitate having a single, untangled source of truth for timing. The conductor is the only script that calls [FMod's gettimeline position](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/ed8862d4a478e06fdf9e18dfb15054c98feca4c7/the-sounds-of-purgatory/scripts/Music%20%26%20Rhythm/conductor.gd#L21-L22) and emits [signals whenever beats occur](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/ed8862d4a478e06fdf9e18dfb15054c98feca4c7/the-sounds-of-purgatory/scripts/Music%20%26%20Rhythm/conductor.gd#L39-L45), giving other scripts easy access to rhythm elements. In addition, since many elements, like player, background, and enemies need to have rhythm elements, a Singleton helps make this source of truth be easily accessible to all nodes. For the WaveManager, I chose a Singleton since I thought there would only ever be one thing that manages the type of wave. Having it not be an autoload allows for easy changing of export variables and resources. Having it be a node also allowed for main to call on it when needed, like 
- The rhythm system is the heart of the game, allowing for rhythm-based gameplay to be reflected in both the players and enemies. The resource based wave system allows for developers to easily balance the waves or add new ones without interacting with code at all.

- Resource Examples: [Wave 1-1](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/resources/wave/wave1/subwave1_1.tres) (Only Ranged and Summoners), [Wave 0-2](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/resources/wave/wave0/subwave0_2melee_boss.tres) (Melee and Ranged enemies, with a Melee boss)

#### Development and Iteration

The rhythm system was fairly easy to implement at first, since I already had the basic outline from a previous project (exercise 3). However, several things had to be changed.
A big thing was adding visual feedback. Even after making bullet damage scale off of timing and syncing the music, [it was still unclear whether or not shooting was tied to the music at all.](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/Jed's-Readme-Update/Comptency_Claims_Picture_Evidence/jed_evidence/Screenshot%202026-12-11%20144049.png). So, I added a diamond so the player could see if they were on beat, with other feedback being added after

For the wave manager, we didn't have one at first, instead [hard coding the enemy and boss spawns in main.gd](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/638ad3c949edaa0e380597756c4d087dd98b5f86#diff-6d08baf818fac38c66655d79935a1979836286824f6c6e5c16466995cbdcd77fR119-R121). While this did work, we did not want all of us to keep editing main. So, I developed the wave manager [in this branch](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/18) so only resources need to be changed, with no code changing needed.

#### Testing and Evaluation

I know that the rhythm elements work since all of the intended effects occurred within testing and playing (i.e, the web version), like the player's damage going up on beat and the melee enemies dashing on beat.

However, during a playtest (the festival) one bug came up with the wave manager and main where the game instantly completed instead of going to the next wave. This was fixed by Cory in [this commit](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/8aa3bedb9778d9f8a55c000040937ee7989dd9e7)

### Your Contribution

The code for the wave manager and conductor was developed by me, besides the FMod integration and a few bug fixes

### Competency 2: Debugging and Testing - Developed
#### Note: This claim was written after the 3:00 PM deadline. If this invalidates the claim, I am completely okay with that. I'm just continuing to write it anyways

I reviewed teammate's branches whenever bugs arose and was able to fix several bugs in systems beside my own.

#### Technical Approach

As systems and features continued to be added, different bugs started emerging within some of them. Our approach to reporting bugs was simply to ask in our group chat for a second pair of eyes, which solved the problem, especially when the fixes were simple but very hard to spot.

#### Development and Iteration

I fixed [two major bugs](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/jed_evidence/bug%20list.png) early in the project:

1. Ranged enemies wouldn't despawn after a wave when others did
2. The player would randomly teleport to a summoner sometimes.

To fix these, I went to the teammate's code and used a rubber-duck debug method along with print statements. For the first one, I noticed that the wave is cleared by freeing all nodes of the type "Enemies." So, I looked at the ranged enemy scene, and after seeing it didn't have that group, [I added it](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/dbdf80ddec25adc2a285b2949de5170d4699f457#diff-6d08baf818fac38c66655d79935a1979836286824f6c6e5c16466995cbdcd77f), which fixed the bug. For the second one, I saw that the player was teleporting when a minion spawned. Then, looking at the minion spawning code, I noticed that a minion was added to the scene, and then being teleported to the summoner. Thinking those two are linked (perhaps by collision), I changed the order of [spawning / teleporting](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/58ddcf43166e9f6722287bdd97c3cbce5c9b6855), fixing the bug.

#### Testing and Evaluation

I made sure my implementation worked locally, and then said my potential fix in the group chat and committed it onto the branch, [describing the bug and the fix in the commit](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/58ddcf43166e9f6722287bdd97c3cbce5c9b6855). Once I got feedback that the fix worked, then I felt more confident merging the branch to main

### Your Contribution

While the systems I debugged in this claim were not mine, the fixes were my idea.

## Member: Cory Pham (GitHub: CoryPham05, Email: copha@ucdavis.edu)

### Main Role: User Interface and Input

As someone managing the User Interface and Input, my goal was to make sure the bullet heaven core mechanic was as clear and concise as possible, testing a variety of options before settling on the best one. I also helped ensure that there was adequate visual feedback when the player successfully progresses through the core gameplay loop, ensuring that the user receives input on what they did right and what they did wrong.

#### Health Bar and Exp Bar

My contributions for this is found in [`main.gd` L94-102](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/main.gd). It's a simple snippet where depending on the the current health of the player and their max health, the length of the progress bar node that the Health Bar is assigned to changes. A label is also added there as a clear indicator of how much health the player has and how much max health they have similar to how Pokemon designs their health bars. These values also avoid going below zero using clampf() for consistency. The Experience Bar is also something that I worked on which follows a similar pattern to the health bar with the addition that it keeps track of the level the player is on. Higher levels ead to more experience pointsn needed to level up and these values can be found in [`player.gd` L41-46](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/player.gd) where the exp growth factor increases exponentially by a factor 1.25 in the variable "exp_growth_factor" each time you level up. The EXP gain also has a problem in which you can level up multilple times for a single kill, such as killing bosses, so there needs to be keep track of these multiple level jumps. These can be found in[`player.gd` L242-254](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/player.gd) in which the exp gain keeps track if the exp that rolls over can cause a double or triple level up; this also works for purely single level ups as well. I transferred the new levels to the signal level_up in which the on_player_level_up() function in [`main.gd` L114-119](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/main.gd) which also triggers a card selection which I'll get into shortly. Overall, these edge cases helped make the game feel a lot more responsive and fair because now you can get subsequent rewards for bigger level up jumps.

#### Enemy Flashes and Damage Indicators

Part of giving the user visual inputs for their own actions is ensuring that the damage they deal is obviously apparent for them to notice. One way to improve is by making the enemies flash white whenever they are hit. This can be found in [`enemy.gd` L118-126](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/Enemies/enemy.gd) where the flash_hit() function is called whenever the enemy takes damage. The tweening allows for independent enemies to have their own flash beginning and end times with the same duration of one second happening on each flash. It also has the ability to reset the flash animation despite being in a flash animation already given that the enemy gets attacked more than once within a one second period, by "killing" the tween. This would be fine enough if the user has a constant damage throughout the entire game, but since our system is an upgrades based rougelite card choosing system, there needs to be another indicator to show quantitative damage values to demonstrate progression to the player. I implemented this in [`enemy.gd` L108-115](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/Enemies/enemy.gd) in which creates a popup scene, where you pass in the amount of damage being produced as well as the enemy's position to create another tween in [`damage_displayed.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/damage_displayed.gd) to instantly show the damage which fades out after roughly half a second. Now, the user has the ability to see their card upgrades impact their damage in real time.

#### Win Screen

The final addition to my UI development was adding a win screen. For this, I mostly copied off of Joshua's Death Screen node and script, and the code can be found here in [`win_screen.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/ui/win_screen.gd). The only difference is just a change in messages being displayed, congratulating the player on collecting the two hearts necessary to beat the game, with those sprites also appearing in the Canvas Layer. Replay and Exit Buttons were also kept just for consistency.

### Sub Role: Narrative Design

Despite Narrative Design being my sub-role, I would say this actually took a lot more effort to make than my main role because the design choices and progression system I implemented stems off of the narrative. Here, I implemented the base format for the card progression based system that the player will use to survive later waves. 

#### Card System

The card data aspect in [`card_data.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/card_data.gd) was originally made by me which serves as the format in what sort of upgrades the cards can impact, whether it's movement speed, perfect timing damage bonus, base damage increase, projectile speed, etc. Later on, more upgrades were added, such as number of projectiles, miss damage leniency, timing leniency, and HP increases that helped diversify the gameplay styles you can make, whether it be an offensive or defensive style. The actually card aspect is found in [`card.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/card.gd) which serves as the blueprint in which the sprites and descriptions of each individual card can be visually applied for the player to differentiate. This is helpful because the whole internal workings of the card doesn't matter that much to the player visually, we just need them to see the relevant descriptions, such as rarity, icon, and a basic description of what the card does. This script provides that format for select features of the card_data to be shown to the player every time the player levels up and gets to choose an upgrade. I made the base card template [`base_card_template.png`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/assets/sprites/card_templates/base_card_template.png) as well as most of the card icons for various upgrades in [`card_icons`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/tree/main/the-sounds-of-purgatory/assets/sprites/card_icons) except for sharp_accidental.png and metronome.png.

#### Centralized Player Stats Hub

To show why I chose the card system aspect to be displayed in this way, it helps to highlight what our earliest prototype of the game looked like. A lot of the statistics we specific towards certain areas. For example, player health, and player movement speed was only held within the player.gd script. Projectile speed and damage was likewise only help in the projectile.gd script. This meant that each time a card upgrade was chosen, you have to refer to a function in the player to apply those upgrades as well as referring to a function in the projectile to apply those upgrades. It would be annoying to modify two scripts every time a new card stat was introduced such as increased number of projectiles. So, I had everything be in one single global autoload in [`player_stats.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/player_stats.gd). The first four stats and their bonuses application in recalculate_stats() and get_shot_damage() was written by me. Other memebers of the group used this template to add their own stats such as bullet pierce and dash cooldown. In this script, everytime a card is chosen from the card pool, which is seen in [`main.gd` L160-190](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/main.gd), the textures load up for the three cards. After the card is picked by the player, the apply_card_upgrade() function adds the stats to the global PlayerStats class to cleanly apply whatever bonuses the card grants. The way it does that is in player_stats.gd, the recalculate_stats() function adds values to all the "bonuses" variables which serves as an accumulator for all the upgrades a player currently has. a bonus of 0.2 on projectile speed, means the bullet is 20% faster, and this same logic can be applied to damage and movement speed. Perfect timing damage bonus is also similar in that regard, but instead of adding a percentage, it adds a + 0.5x multipler for example, which would increase the damage bonus from 1.5x to 2x when a perfect timing is hit. Ultimately, the card system was a way for me to organize the player stats in a way where adding upgrades could be made simpler, and the system itself allowed for each run to be different each time because different upgrade and playstyle options are possible.

### Other Work

The other stuff I worked on was mainly debugging, balancing, and sprite related.

#### Ranged, Minion, Heart and Summoner Enemy Sprites

These can be found here: [`Minion`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/assets/sprites/minionEnemy/minion.png)
[`Ranged Boss`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/assets/sprites/rangedBoss/ranged_boss.png)
[`Ranged Enemy`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/assets/sprites/rangedEnemy/range.png)
[`Summoner`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/assets/sprites/summonerEnemy/summoner.png)
[`Heart Fragment`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/assets/sprites/environment/heart_fragment.png)

#### Melee Boss Balancing

The festival made us realize that the melee boss was kind of trivial since the movements did not need to be too complex to beat it. All you needed to do was walk in a single direction and repeatedly fire. So, I made it so that the boss feels more erratic, quick and snappy in [`melee_boss.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/Enemies/Bosses/melee_boss.gd). The new additions that were added onto Ethan's base melee boss script was the quick_speed and quick_distance variables. Where when an enemy goes outside the quick_distance's range of 800, it moves faster as a result. This makes it so that it becomes way more difficult to just dash away from the boss, since the boss can always maintain a certain distance from you. Secondly, the windup time for the lunge was changed from 1 second to half a second. This change dramatically improved the boss's gameplay since it is quick enough to lunge and get extremely close to the player, which in turn allowed it to use its other attacks such as hazards more frequently. 

#### Double Heart Collection Bug Fixing

The heart collection bug was something that was puzzling during the festival since it was so infrequent, and occurred every time a player levels up twice from defeating a boss. For this, I just made it so that when the player's collision box was inside another heart after it already picked one up at the same spot, the collection won't double count, as seen in [`hearthalf.gd` L18-20](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/hearthalf.gd)

 #### Only One Card Picked For Multiple Level Ups at Once Bug Fixing

 There was also another bug in which after leveling up more than once from a single boss kill, the player only gets to choose once card, which made the game feel unfair since the player doesn't have time to manage their exact exp amounts needed to avoid the bug completely. To fix this I added a global variable to the main script [`main.gd` L42](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/main.gd) called is_opening_card_ui. This makes sure that the ui only closes after all the cards have been selected from the multiple level ups instead of exiting and reentering, which causes certain timing issues since you're adding/freeing the card queue and pausing/unpausing the game tree at very close frames to one another.

---

### Claim 1: Versioning and Team Development - Mastered 

**GitHub Username:** CoryPham05

**Relevant Game System(s):** merges, stashes, pull requests, status checks

#### Claim
I am claiming Mastered in Versioning and Team Development for being able to successfully integrate changes in my own branches and ensuring latest changes are up to date with main, as well as stashing important data if merges go wrong so that I can pull that data back up again if need be. When merging to main, I also ensure that it works on my local device before pushing so that main won't break when I add my changes.

#### Technical Approach
During the early days of the project, pushing to main directly was not that consequential, because the code we worked with was small in size and fixes can be found easily because there are less places to look. However, as the project grew, we needed to make several branches to ensure that nothing breaks in main, since tiny changes to scripts in one area of the project can cascade into errors across the whole project, so we needed to find a way to isolate parts before having them constitute the whole. In my case, I focused primarily on the card-system branch as it was my form of narrative design and how to balance the card upgrades so that the progression felt natural. 

#### Development and Iteration
Before any work, I wanted to ensure I always got the status of the main branch to ensure that the code on my local machine was up-to-date. After everything is verified, I worked on my card-system branch, which included modifying certain values for certain cards to balance buffs, increasing the cards that fall into certain rarities (such as uncommon) and increasing their buffs accordingly to allow for more flexibility for different playstyles. (Uncommon cards at the time were primarily used for defensive health-driven playstyles). Sometimes, the main branch gets updated whenever I'm working on something, so to ensure nothing breaks before I pull the latest version, I stash whatever changes I made before pulling from main again before popping those changes out in my local machine, fixing any conflicts along the way.

#### Testing and Evaluation 
Testing involved doing a run-through of my changes by playing the game in Godot. Any sprite formatting errors or visibility issues or weird buffs was noticeable and modified accordingly in the local machine. During merging, I noticed a lot of issues came from renaming files or putting the same scripts in other folders or subfolders. To deal with this, I just commited what I thought was non-conflict first sucha s sprite additions before dealing with conflictive pieces of code. 

#### Your Contribution 

Added Sprites to most of the cards and changed card statistics and PlayerStats integration for unified stat application and merged without conflict to main. AI was only used when asking how to check branch status.

#### Supporting Evidence

[`Commit History 1`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/97d9989ac2bdf7121a1504d4534ff603a0b255c8)
[`Commit History 2`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/7ce8372eb91717704bb9bcdfff53a2adb1f458cd)
[`Commit History 3`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/1e18c7067209c9787722f5d33fe416cc7d133734)
[`Commit History 4`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/fda773ea7d391edb9603f5629564ee512f3a988d)
[`Evaluation`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/cory_evidence/supportingEvidence1.png)

### Claim 2: Debugging and Testing - Developed

**GitHub Username:** CoryPham05

**Relevant Game System(s):** 

#### Claim
I am claiming Developed in Debugging and Testing for being able to locate bugs in why things go unexpectedly depending on certain conditions. This involved finding the bug, how to replicate the bug, and how to make the conditions possible for the bug to happen disappear.

#### Technical Approach
The first part was finding potential cases for bugs. Usually this involved edge case testing to see if the code is consistent throughout. So before the festival, I went to play a full round of the game to see what came up. One of the most apparent was the collecting two hearts after one boss kill bug which only happened after levelling up twice for some apparent reason. Normally, one boss usually results in one heart fragment, and collecting two hearts automatically triggered the win screen, meaning the range boss gets completely skipped. This was especially bad for the festival, since the whole run could take up to 4 minutes, and having the win screen displayed early was tedious if people wanted to get through the full game.

#### Development and Iteration
First, I replicated the conditions for the bug. Although it wasn't guaranteed, I needed to put myself in a position where levelling up twice from a single kill was possible. This put me in a situation where I would be Level 5. with 3 or 4 EXP remaining to spare before I leveled up, meaning after I killed the melee boss, which was roughly 100 exp, I could force a double level up to give myself a chance to get the bug. Once the bug occurs, the next step involves finding the reason why. In this case, there was a lot of times when freeing and unfreeing at different frames could cause issues since these instructions probably weren't atomic, and could be prone to race conditions, which meant it can cause weird behavior such as only picking one card after leveling up twice because the cards get freed before the player is able to choose. So having a global variable, which serves as an enforcer that lets the player pick all their cards worked well [`places with global variable` L122, L129, L145](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/the-sounds-of-purgatory/scripts/main.gd). The double hearts collection was also fixed by just making any duplicate hearts un-pickupable by disabling their collisions once one has been collected from a boss. 

#### Testing and Evaluation 
Although it was not guaranteed, repeated iterations of testing the conditions for where the bug was previously possible worked well. Ethan and I confirmed that the changes to the code helped mitigate the bugs in at least some sense.

#### Your Contribution 
Fixed double heart collection bug and one card picked despite multiple level ups bug. Ethan did the hearthalf script for when a boss drops the heart upon death, I just fixed the bugs resulting from that.

#### Supporting Evidence
[`Commit`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/8aa3bedb9778d9f8a55c000040937ee7989dd9e7)
[`Initial Response`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/cory_evidence/SupportingEvidence3.png)
[`Feedback`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/main/Comptency_Claims_Picture_Evidence/cory_evidence/SupportingEvidence2.png)





