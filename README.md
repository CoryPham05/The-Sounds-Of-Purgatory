# The Sounds of Purgatory

## Summary

You are a fallen musician who just died from a sudden accident. Your soul is stuck in purgatory consumed with regret due to not being able to fulfill your own potential and is now awaiting judgment. An unknown entity offers you a chance to guarantee a ticket into eternal paradise (or rebirth) through a gauntlet of wave surviving trials. 

Dodge the unfortunate souls who wish to keep you here, choose your upgrades and cards wisely to strategically improve your deck and find fragments of your heart. Successfully reconstructing your heart will grant you another chance to become a successful musician in life; fail and your soul is trapped in a state of agony and despair (how some people describe hell with your wills and souls being trapped).


## Project Resources

[Web-playable version of your game.](https://panobato.itch.io/sounds-of-purgatory)  
[Trailer]()  
[Press Kit]()  
[Proposal](https://docs.google.com/document/d/1x-kSHI8jYrBbZdG6c_gncq-SLyfM-VUn9Ea7PKKSD08/edit?usp=sharing)  

## Gameplay Explanation

**In this section, explain how the game should be played. Treat this as a manual within a game. Explaining the button mappings and the most optimal gameplay strategy is encouraged.**

**Add it here if you did work that should be factored into your grade but does not fit easily into the prescribed roles! Please include links to resources and descriptions of game-related material that does not fit into roles here.**

# External Code, Ideas, and Structure

If your project contains code that 1) your team did not write, and 2) does not fit cleanly into a role, please document it in this section. Please include the author of the code, where to find the code, and note which scripts, folders, or other files comprise the external contribution. Additionally, include the license for the external code that permits you to use it. You do not need to include the license for code provided by the instruction team.

If you used tutorials or other intellectual guidance to create aspects of your project, include reference to that information as well.

# Team Member Contributions

This section be repeated once for each team member. Each team member should provide their name and GitHub user information.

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

## Member: Joshua C. (GitHub: jjc914, Email: jjchasnov@ucdavis.edu)

### Main Role: Technical Artist

As the team's technical artist, I worked on systems that turned gameplay events into visual feedback. I also worked on the procedural environment that the player roams, using random generation to create an infinite world. My focus was on keeping the screen readable so the player can track the beat, their own attacks, and the enemies at once. 

#### VFX Architecture

VFX are decoupled from gameplay. Gameplay scripts only emit signals (e.g. an enemy's `enemy_death` and the player's `hurt`). The VFX manager listens for `SceneTree.node_added` and connects itself to the player and enemy's signals when they enter the scene ([`vfx_manager.gd` L19–39](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/vfx/vfx_manager.gd#L19-L39)). This follows the observer pattern learned from class: enemy and player scripts contain no effect code, so it is easy to add enemy types without touching VFX. 

Signals also pass along the data an effect needs. For example, on enemy death, a death particle effect plays at the enemy's body center ([`vfx_manager.gd` L42–45](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/vfx/vfx_manager.gd#L42-L45)). The manager uses the enemy's `center()` instead of its `global_position` because y-sorting moved each enemy's origin to its feet, so spawning at `global_position` would place effects on the ground ([`enemy.gd`, L59–61](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Enemies/enemy.gd#L59-L61)). The effect then frees itself on a timer ([`death_effect.gd` L6–10](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/vfx/death_effect.gd#L6-L10)).

![Enemy death effect](joshua_evidence/role_0.gif)

Later, I also extended the VFX manager with screen shake and an enemy spawn-in effect ([`vfx_manager.gd` L48–96](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/vfx/vfx_manager.gd#L48-L96), [`9c10d79`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/9c10d79f221504f587ff8ef07f7e628b2e620315)). Because the VFX manager is independent of gameplay systems, this only took connecting one more signal (the player's `hurt`) and adding the effect functions. The only change outside of the manager was implementing a shake offset in the camera so that shaking doesn't fight other camera effects ([`camera_control.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/camera_control.gd)). 

#### Procedural Environment

The environment is generated from noise and rendered with a custom shader ([`environment_generator.gd`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Environment/environment_generator.gd), [`environment.gdshader`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/blob/95067112fa1465ae9bbde414e6f77fcf369bfc52/the-sounds-of-purgatory/scripts/Environment/environment.gdshader),
[`62ecbec`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/62ecbec40a9cf0fb47fac6749636a3099cfda5dd)).

The world is generated in chunks, and only those within `load_radius` (which is set to 1) chunks of the camera exist. Chunks are created and freed as the camera moves. Each chunk is generated as a 256x256 texel image, with each texel covering 8x8 world pixels. Perlin noise is used to decide where grass patches are: the shader thresholds it with a `smoothstep` edge and creates a dark rim around each patch to seperate the grass from the dirt. Variation in the grass is created by adding dark patches with a similar technique of thresholding with a fractal Perlin noise texture with 2 octaves. Variation in the dirt is created by using a second fractal Perlin noise texture with 3 octaves to brighten or darken the dirt. In addition, the last texel of each chunk is repeated in the neighboring chunk in order to maintain a perfect seam. 

For each chunk, objects are scattered randomly. Both the CPU and the GPU keep copies of each chunk's noise image, so gameplay code can ask whether a position has grass or dirt. Using this, grass and dirt have separate object pools for scattering with weighted picks. Rejection sampling places objects with a minimum radius around each object, keeping spacing semi-consistent. This radius is enforced across chunk boundaries with the conservative method of enforcing a "dead zone" of half the maximum object radius each side. 

The ground texture maintains consistency by, on chunk creation, uploading the offset noise texture depending on where in world space the chunk is being created. Variations in the grass and dirt are kept consistent by sampling the textures in world space. Each chunk's scattering is kept consistent by seeding it with the world seed and the chunk coordinates, so that any chunk generated at the same position will be the same. 

![Environment](joshua_evidence/role_1.png)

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

![Environment](joshua_evidence/role_2.gif)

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

---

### Claim 1: Versioning and Team Development - Mastered

**GitHub Username:** jjc914

**Relevant Game System(s):** Team development workflow

#### Claim

I am claiming Mastered in Versioning and Team Development for keeping my work integrated safely with a six-person team. I worked on one feature branch per major change, rebased onto `main` before opening a pull request so that conflicts can be resolved and tested on my branch before merging onto `main`. The team communicated on Discord to provide changelogs for each pull request.

#### Technical Approach

In order to keep the `main` branch clean, I used one branch per feature, named for the feature ([`Enemy-VFX`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/9), [`Beat-VFX`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/10), [`Environment`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/12), [`VFX-details`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/16), [`screen-shake`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/19), [`multishot`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/20), [`Enemy-Fixes`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/23), [`Death-Screen`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/26), [`Tutorial-Fixes`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/28)), merged through pull requests, with commit prefixes describing the nature each change. The only exception to this rule are documentation-only README changes, since they are low-risk. I rebased my feature branches onto the latest `main` and resolved any conflicts locally, where I could open the project in Godot and check that scenes still ran correctly. This let me easily merge back into `main` without any merge conflicts, since they were all already resolved on my branch. For each larger pull request, I also posted a changelog on our team Discord so teammates knew what had changed.

#### Development and Iteration

Throughout the course of the project, this strategy of using feature branches and rebasing before merging was effective, but it wasn't perfect. There were times where my pull requests would have a design conflict with other work. In such cases, I would open the pull request and send the changelog in our team Discord. Then, I would wait for a teammate to try it before merging. For example, my [`Beat-VFX`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/10) branch reworked shooting to one shot per beat, which affected other teammates' upgrade work. So, I sent a changelog to the group chat and asked for feedback: [Beat-VFX changelog](joshua_evidence/claim1_0.png). Ethan tested it and gave feedback on timing windows, difficulty, and readability: [PR feedback and confirmation](joshua_evidence/claim1_1.png). With the team aware of the change, I merged the pull request ([`f0f8cef`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/f0f8ceff50c73900f5958a10e2003e6b686a027f)), and later replaced the fire-rate upgrades with multishot ([`fe0c3de`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/fe0c3de2a52a8d110a1620470eefe39f7d2f15e0)). Before merging, I also had to resolve a code conflict by merging `main` into the branch ([`1192388`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/commit/119238806a701b10b12c8ccabf9d93f96f26ba88)).

#### Testing and Evaluation

I merged a total of 9 pull requests, 8 of which merged cleanly. The conflict case is discussed above. None of my merges required a follow-up fix to `main`, so I think that it was a pretty effective solution. However, there are some ways to improve on it. Our pull requests rarely required review before merging. Changelogs coordinated who was working on what, but there was no mechanism in place to ensure that the changes worked and is compatible with main. A rule of one reviewer per pull request (enforcable with GitHub) could have improved our repository management. 

#### Your Contribution

I wrote the commits and the PRs. I used AI to help resolve difficult conflicts when rebasing my feature branch to the current `main`. 

#### Supporting Evidence

- [`Enemy-VFX`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/9), [`Beat-VFX`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/10), [`Environment`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/12), [`VFX-details`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/16), [`screen-shake`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/19), [`multishot`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/20), [`Enemy-Fixes`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/23), [`Death-Screen`](https://github.com/CoryPham05/The-Sounds-Of-Purgatory/pull/26) - Pull requests I made to merge feature branches.
- [Beat-VFX changelog](joshua_evidence/claim1_0.png) - An example of a changelog I sent after making a pull request that conflicted with other work.
- [PR feedback and confirmation](joshua_evidence/claim1_1.png) - The feedback I got after making the above pull request.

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

**Relevant Game System(s):** 

#### Claim

What competency are you claiming? Briefly describe the work you did on the game that demonstrates this competency. Be specific about what you are claiming to know and be able to do.

#### Technical Approach

Describe the problem you were trying to solve and how you went about solving it.

- What were the gameplay and technical considerations?
- What techniques, algorithms, data structures, or software design patterns did you make use of?
- Why did you choose this approach? What other approaches did you consider?
- How does your work fit into the other systems of the game?

Include links to the relevant portions of the codebase as part of your explanation. Use links to specific lines of code, functions, scenes, and resources where appropriate.

#### Development and Iteration

Describe the evolution of your work over the course of the project. The final implementation is only part of what we are interested in here. How did you arrive at it?

Some things worth discussing:

- Your initial approach to the problem.
- Problems you encountered and how you went about solving them.
- Changes to your implementation and the reasoning behind them.
- Approaches that did not work out.
- Changes made as a result of playtesting or feedback from your teammates.
- Refactoring and integration with other game systems.

Make liberal use of links to commits, comparisons between commits, pull requests, issues, prototypes, and other artifacts of your development process. Explain what is of interest in each of the things you link to.

#### Testing and Evaluation

How do you know your implementation works? Does it accomplish what you wanted it to from both a technical and a game design perspective?

Include evidence of testing, debugging, and/or playtesting. Discuss any interesting edge cases, shortcomings of your implementation, or problems that remain unsolved.

#### Your Contribution

Be clear about what work was yours, particularly when working on a system with other members of your team.

Identify any significant use of existing code, engine functionality, third-party libraries, tutorials, or generative AI. What did you make use of and what did you have to figure out or implement yourself?

#### Supporting Evidence

- [Link] - Description of what this demonstrates.
- [Link] - Description of what this demonstrates.
- [Link] - Description of what this demonstrates.
