# What makes a match fair and fun

- A match should take three to five minutes. (BRIEF.md, "The game")
- The map being the same for both sides did not make the rules fair: the first rival, playing itself, won 18 of 20 matches as red. The rules themselves favoured a side. (pull requests 4 and 8, round 1)
- Making the rules treat both sides as mirror images, with the fighter at speed 50 and cost 12, took 40 matches of the rival against itself from 6 won by blue and 34 by red to 19 and 21, and the median match from 1.7 to 3.8 minutes. 35 of the 40 took 3 to 5 minutes. (pull request 8, round 1; seeds 1 to 40)
- `test/mirror.test.js` fails any rule that favours a side. (pull request 8, round 1)
