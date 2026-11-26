## Damage/Health
**Health Scaling**
A runner's HP is an inverse of their kill threshold, compared to their current taken damage. This is equivalent to the formula $max(50, floor(300 ÷ (floor(totalrunners ÷ 2) + 1) × totalkillers))$

**Examples**

| Runner:Killer Ratio | Kill Threshold | Total Percentage |
| ------------------- | -------------- | ---------------- |
| 1:1                 | 300            | 100%             |
| 2:1                 | 150            | 50%              |
| 4:1                 | 75             | 34%              |
| 4:2                 | 200            | 67%              |

**Damage Sources**
1. Note: As player `Health` is normally a float, all taken damage is multiplied by $10$ and stored as an integer for the purposes of damage tracking. 

| Source                         | Damage                                                                                                                           |
| ------------------------------ | -------------------------------------------------------------------------------------------------------------------------------- |
| Base Damage                    | $3.0$                                                                                                                            |
| Bow Arrow                      | $ceil(2-arrowspeed)$<br>Estimated (0.1s): $1.0$<br>Estimated (0.2 – 0.8s): $5.0$<br>Estimated (0.9): $6.0$                       |
| Bow Arrow<br>(Critical Charge) | Adds a random value between $0$ and:<br>$x = arrowdamage$<br>$(\frac{3x}{2}) + 2$<br>Estimated: $6.0$ – $11.0$<br>Average: $9.0$ |
| Crossbow Arrow                 | $ceil(2-arrowspeed)$<br>Estimated: $9.75$                                                                                        |
| Environment (e.g cacti)        | Typically $1.0$                                                                                                                  |
| Rat Trap                       | $6.0$                                                                                                                            |
| Trident (Melee)                | $basedamage + 5.0$                                                                                                               |
| Trident (Ranged)               | $8.0$                                                                                                                            |

## Points
**Point Sources**
1. Note: All points are stored as integers and then divided by $10$ in display (i.e `10` → `1.0`)

| Source                     | Context                                               | \# of Points               | Applicable Teams/Skills       |
| -------------------------- | ----------------------------------------------------- | -------------------------- | ----------------------------- |
| Assist Band                | Stunning the killer right before a band is claimed    | $5$                        | Alchemist, Puppeteer, Brawler |
| Assist Finish              | Having a revived runner cross the finish line         | $totalsegments × 5$        | Medic                         |
| Attack Runner              | Dealing damage to a runner                            | $(damagedealt+5)/4$        | Killer                        |
| Claim Band                 | Crossing a band that has not yet been claimed         | $10$                       | Runner                        |
| Cross Band                 | Crossing a band after it has already been claimed     | $5$                        | Runner                        |
| Cross Finish               | Crossing the finish line during the endgame timer     | $(totalsegments × 5) - 10$ | Runner                        |
| Cross Finish (First)       | Crossing the finish line before anyone else           | $totalsegments × 5$        | Runner                        |
| Hurt Clone                 | Hurting the clone of a Gemini                         | $3$                        | Runner (vs Gemini)            |
| Indirect Kill              | Having a runner die without landing the killing  blow | $(kill threshold+5) / 8$   | Killer                        |
| Kill Runner                | Landing the killing blow on a runner                  | $(kill threshold + 5) / 4$ | Killer                        |
| Revive Runner              | Reviving a runner                                     | $claimedsegments × 3$      | Medic                         |
| Stun Killer (Large Puppet) | Having the killer hit a large puppet, and get stunned | $30$                       | Puppeteer                     |
| Stun Killer (Small Puppet) | Having the killer hit a small puppet, and get stunned | $15$                       | Puppeteer                     |

**Variables**

| Variable Name     | Explanation                                                                                     |
| ----------------- | ----------------------------------------------------------------------------------------------- |
| $totalsegments$   | The # of segments that have generated                                                           |
| $claimedsegments$ | The # of segments that have been claimed by any runner                                          |
| $damagedealt$     | The # of damage dealt to the target before triggering                                           |
| $killthreshold$   | The # of damage needed before a runner dies (inverted HP)                                       |
| $basedamage$      | The player's `minecraft:attack_damage` attribute<br>(Equivalent to their unarmed attack damage) |
| $totalrunners$    | The # of runners present at the start of the round                                              |

## Skills
### Runner Skills
#### Jumper

| **Charge** | **Required Time** |    Jump Strength    |
| :--------: | :---------------: | :-----------------: |
|  0 (Base)  |        N/A        | 0.42 (1.25 blocks)  |
|     1      |       0.0s        | 0.57 (2.51 blocks)  |
|     2      |       0.5s        | 0.72 (3.28 blocks)  |
|     3      | 1.0s (1.5s total) | 0.87 (5.09 blocks)  |
|     4      | 1.5s (3.0s total) | 1.02 (9.69 blocks)  |
|     5      | 2.0s (5.0s total) | 1.17 (7.24 blocks)  |
|     6      | 2.5s (7.5s total) | 1.32 (13.88 blocks) |
