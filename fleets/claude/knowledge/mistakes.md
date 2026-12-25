# Mistakes reviews and checks caught

- A ship's tests ran on a stand-in for the rules, so they could pass while the ship failed in a match. Test it in a real match. Seen twice. (pull requests 6 and 7, round 1)
- An effect meant to be gradual came in one lump a second. Apply a rate at every step. (pull request 6, round 1)
- A test left out the case the task named, that a ship does not heal itself. (pull request 6, round 1)
- Thin or dark shapes were hard to see on the dark map. Look at the pictures at the size a ship has in play. Seen twice. (pull requests 6 and 7, round 1)
- GUIDE.md gave a wrong count of the checks, and the review missed it. Compare what a guide says with the code it describes. (pull requests 5 and 8, round 1)
