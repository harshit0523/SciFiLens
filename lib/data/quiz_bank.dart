// Local quiz categories and questions used by the quiz feature.
import '../models/learning_content.dart'; // Typed classes describing movies, concepts, and quiz content.

const quizCategories = [
  'General Science',
  'Physics',
  'Movie Science',
  'Scientists',
];

const quizBank = <QuizQuestion>[
  QuizQuestion(
    prompt: 'What does a light-year measure?',
    options: [
      'A duration of one year',
      'A distance',
      'The brightness of a star',
      'A planet’s age',
    ],
    answerIndex: 1,
    explanation:
        'A light-year is the distance light travels through a vacuum in one year.',
    category: 'General Science',
    difficulty: 'Easy',
  ),
  QuizQuestion(
    prompt: 'Which force keeps planets in orbit around the Sun?',
    options: ['Friction', 'Magnetism', 'Gravity', 'Buoyancy'],
    answerIndex: 2,
    explanation:
        'The Sun’s gravitational attraction continually changes a planet’s direction, keeping it in orbit.',
    category: 'Physics',
    difficulty: 'Easy',
  ),
  QuizQuestion(
    prompt: 'Why is the opening storm in The Martian scientifically unlikely?',
    options: [
      'Mars has no wind',
      'Mars’s thin atmosphere cannot push with the force shown',
      'Mars has no dust',
      'Wind moves faster than light',
    ],
    answerIndex: 1,
    explanation:
        'Mars can have fast winds, but its low atmospheric density means they exert much less force than comparable winds on Earth.',
    category: 'Movie Science',
    difficulty: 'Medium',
  ),
  QuizQuestion(
    prompt: 'What is the SI unit of electric current?',
    options: ['Volt', 'Ohm', 'Watt', 'Ampere'],
    answerIndex: 3,
    explanation:
        'Electric current is measured in amperes (amps), named after physicist André-Marie Ampère.',
    category: 'Physics',
    difficulty: 'Easy',
  ),
  QuizQuestion(
    prompt: 'Which scientist is associated with the laws of planetary motion?',
    options: [
      'Johannes Kepler',
      'Rosalind Franklin',
      'Michael Faraday',
      'Ada Lovelace',
    ],
    answerIndex: 0,
    explanation:
        'Johannes Kepler formulated three laws describing planetary orbits from astronomical observations.',
    category: 'Scientists',
    difficulty: 'Medium',
  ),
  QuizQuestion(
    prompt:
        'What happens to time for a fast-moving traveler relative to a stationary observer?',
    options: [
      'It is measured to pass more slowly for the traveler',
      'It stops for every observer',
      'It always passes more quickly for the traveler',
      'It is unaffected at any speed',
    ],
    answerIndex: 0,
    explanation:
        'Special relativity predicts time dilation: a moving clock is measured to tick more slowly relative to an observer in another inertial frame.',
    category: 'Movie Science',
    difficulty: 'Hard',
  ),
  QuizQuestion(
    prompt:
        'A radioactive isotope has a half-life of 6 hours. What fraction remains after 18 hours?',
    options: ['One half', 'One quarter', 'One eighth', 'One sixteenth'],
    answerIndex: 2,
    explanation:
        'Eighteen hours is three half-lives. The remaining fraction is (1/2)³ = 1/8, or 12.5%.',
    category: 'General Science',
    difficulty: 'Hard',
  ),
  QuizQuestion(
    prompt:
        'A planet’s mass and radius both double. How does its surface escape speed change?',
    options: [
      'It doubles',
      'It halves',
      'It stays the same',
      'It increases by √2',
    ],
    answerIndex: 2,
    explanation:
        'Escape speed is proportional to √(M/R). Doubling both mass and radius leaves M/R unchanged, so the escape speed is unchanged.',
    category: 'Physics',
    difficulty: 'Hard',
  ),
  QuizQuestion(
    prompt:
        'Two observers measure the same light pulse in vacuum while moving relative to each other. Which measurement is invariant in special relativity?',
    options: [
      'The pulse’s speed',
      'The pulse’s frequency',
      'The distance to its source',
      'The time between emission and detection',
    ],
    answerIndex: 0,
    explanation:
        'Every inertial observer measures light in vacuum at the same speed, c. Frequency, distance, and elapsed time can depend on the observer’s frame.',
    category: 'Physics',
    difficulty: 'Hard',
  ),
  QuizQuestion(
    prompt:
        'Which result would most strongly support a scientific claim that a new material blocks cosmic radiation?',
    options: [
      'A single unshielded detector reads lower once',
      'Repeated controlled tests show reduced detector counts behind the material',
      'The material looks dense',
      'A simulation produces one favorable run',
    ],
    answerIndex: 1,
    explanation:
        'Repeated measurements with suitable controls help separate a real shielding effect from background variation and measurement error.',
    category: 'Scientists',
    difficulty: 'Hard',
  ),
  QuizQuestion(
    prompt:
        'A study finds that people who sleep more score higher on a test. What is the main reason this result alone cannot show that sleep caused higher scores?',
    options: [
      'A correlation can be explained by other variables or reverse causation',
      'Test scores cannot be measured numerically',
      'Sleep has no effect on the brain',
      'All observational studies are useless',
    ],
    answerIndex: 0,
    explanation:
        'An observed association does not rule out confounders, such as health or study habits. A carefully designed experiment can provide stronger causal evidence.',
    category: 'Scientists',
    difficulty: 'Hard',
  ),
];
