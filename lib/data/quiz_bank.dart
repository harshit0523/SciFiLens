import '../models/learning_content.dart';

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
];
