enum SkillGroup { balance, jump, crawl, stretch, crossBody }

class Move {
  const Move(this.id, this.animal, this.prompt, this.group, this.bigSpace);

  final String id;
  final String animal;
  final String prompt;
  final SkillGroup group;
  final bool bigSpace;
}

/// The 30 moves, from docs/MOVES.md.
const List<Move> kMoves = [
  Move(
    'flamingo',
    'Flamingo',
    'Stand on one leg like a flamingo!',
    SkillGroup.balance,
    false,
  ),
  Move(
    'heron',
    'Heron',
    'Tiptoe slowly like a heron!',
    SkillGroup.balance,
    false,
  ),
  Move(
    'owl',
    'Owl',
    'Stand still on your toes and look around like an owl!',
    SkillGroup.balance,
    false,
  ),
  Move(
    'sloth',
    'Sloth',
    'Kneel on one knee and reach up slowly like a sloth!',
    SkillGroup.balance,
    false,
  ),
  Move(
    'cat',
    'Cat',
    'Walk along a pretend line like a cat on a wall!',
    SkillGroup.balance,
    true,
  ),
  Move(
    'penguin',
    'Penguin',
    'Waddle on your heels like a penguin!',
    SkillGroup.balance,
    true,
  ),
  Move('frog', 'Frog', 'Hop like a frog!', SkillGroup.jump, false),
  Move('bunny', 'Bunny', 'Do little bunny hops!', SkillGroup.jump, false),
  Move(
    'grasshopper',
    'Grasshopper',
    'Jump side to side like a grasshopper!',
    SkillGroup.jump,
    false,
  ),
  Move(
    'monkey',
    'Monkey',
    'Jump up and reach high like a monkey!',
    SkillGroup.jump,
    false,
  ),
  Move(
    'kangaroo',
    'Kangaroo',
    'Do big kangaroo jumps forward!',
    SkillGroup.jump,
    true,
  ),
  Move(
    'deer',
    'Deer',
    'Leap over a pretend log like a deer!',
    SkillGroup.jump,
    true,
  ),
  Move(
    'bear',
    'Bear',
    'Walk on your hands and feet like a bear!',
    SkillGroup.crawl,
    false,
  ),
  Move(
    'puppy',
    'Puppy',
    'Crawl on your hands and knees like a puppy!',
    SkillGroup.crawl,
    false,
  ),
  Move(
    'turtle',
    'Turtle',
    'Crawl very slowly like a turtle!',
    SkillGroup.crawl,
    false,
  ),
  Move(
    'inchworm',
    'Inchworm',
    'Walk your hands out and your feet in like an inchworm!',
    SkillGroup.crawl,
    false,
  ),
  Move('crab', 'Crab', 'Walk sideways like a crab!', SkillGroup.crawl, true),
  Move(
    'crocodile',
    'Crocodile',
    'Slide on your tummy like a crocodile!',
    SkillGroup.crawl,
    true,
  ),
  Move(
    'giraffe',
    'Giraffe',
    'Stretch up tall like a giraffe!',
    SkillGroup.stretch,
    false,
  ),
  Move(
    'snake',
    'Snake',
    'Lie on your tummy and lift your head like a snake!',
    SkillGroup.stretch,
    false,
  ),
  Move(
    'butterfly',
    'Butterfly',
    'Sit and flap your knees like a butterfly!',
    SkillGroup.stretch,
    false,
  ),
  Move(
    'starfish',
    'Starfish',
    'Stretch out wide like a starfish!',
    SkillGroup.stretch,
    false,
  ),
  Move(
    'elephant',
    'Elephant',
    'Bend down and swing your trunk like an elephant!',
    SkillGroup.stretch,
    false,
  ),
  Move(
    'lion',
    'Lion',
    'Stretch your claws and give a big lion yawn!',
    SkillGroup.stretch,
    false,
  ),
  Move(
    'duck',
    'Duck',
    'March like a duck, hand to the other knee!',
    SkillGroup.crossBody,
    false,
  ),
  Move(
    'octopus',
    'Octopus',
    'Cross your arms and wave them like an octopus!',
    SkillGroup.crossBody,
    false,
  ),
  Move(
    'fish',
    'Fish',
    'Swim with big crossing arms like a fish!',
    SkillGroup.crossBody,
    false,
  ),
  Move(
    'koala',
    'Koala',
    'Climb a pretend tree like a koala!',
    SkillGroup.crossBody,
    false,
  ),
  Move('horse', 'Horse', 'Gallop like a horse!', SkillGroup.crossBody, true),
  Move('zebra', 'Zebra', 'Skip like a zebra!', SkillGroup.crossBody, true),
];

Move moveById(String id) => kMoves.firstWhere((m) => m.id == id);
