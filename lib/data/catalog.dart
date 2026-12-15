// Bundled starter content lets core movie and science pages work offline.
import '../models/learning_content.dart'; // Typed classes describing movies, concepts, and quiz content.

const movies = <Movie>[
  Movie(
    id: 'interstellar',
    title: 'Interstellar',
    year: 2014,
    genre: 'Space',
    tagline: 'A journey across a distant galaxy and the limits of gravity.',
    science: 'Black holes, relativity, orbital mechanics',
    getsRight:
        'Time dilation near a massive object follows general relativity.',
    getsWrong:
        'A survivable orbit so close to a rapidly spinning black hole needs very specific conditions.',
    color: 0xFF4E7191,
  ),
  Movie(
    id: 'the-martian',
    title: 'The Martian',
    year: 2015,
    genre: 'Space',
    tagline: 'One astronaut. One planet. A lot of problem-solving.',
    science: 'Botany, chemistry, orbital navigation',
    getsRight:
        'Growing food, recycling resources, and careful engineering matter on Mars.',
    getsWrong:
        'Mars has a very thin atmosphere; the opening storm could not exert the force shown.',
    color: 0xFFB75D46,
  ),
  Movie(
    id: 'arrival',
    title: 'Arrival',
    year: 2016,
    genre: 'Mind & Time',
    tagline: 'Language, perception, and a first contact unlike any other.',
    science: 'Linguistics, cognition, relativity',
    getsRight:
        'Learning a language can shape how people categorize and attend to the world.',
    getsWrong:
        'There is no evidence that language learning grants perception of future events.',
    color: 0xFF656E85,
  ),
  Movie(
    id: 'her',
    title: 'Her',
    year: 2013,
    genre: 'AI',
    tagline: 'An intimate story about people and artificial intelligence.',
    science: 'Machine learning, human-computer interaction',
    getsRight:
        'Conversational systems can feel personal and reshape social habits.',
    getsWrong:
        'Today’s language models do not have established evidence of subjective experience.',
    color: 0xFFB56F68,
  ),
  Movie(
    id: 'gravity',
    title: 'Gravity',
    year: 2013,
    genre: 'Space',
    tagline: 'A tense survival story in low Earth orbit.',
    science: 'Orbital motion, microgravity, spaceflight',
    getsRight:
        'Objects in orbit move at high speed, and spacewalks require careful tethering.',
    getsWrong:
        'Several spacecraft shown occupy different orbits that cannot be reached so easily.',
    color: 0xFF526D8A,
  ),
  Movie(
    id: 'big-hero-6',
    title: 'Big Hero 6',
    year: 2014,
    genre: 'Robotics',
    tagline: 'A healthcare robot helps a young inventor find his way.',
    science: 'Robotics, sensors, materials',
    getsRight:
        'Soft, responsive robots and human-centered medical devices are active research areas.',
    getsWrong:
        'A compact robot cannot infer every health condition from a quick, general scan.',
    color: 0xFF536B83,
  ),
];

const concepts = <ScienceConcept>[
  ScienceConcept(
    id: 'gravity',
    title: 'Gravity & spacetime',
    category: 'Physics',
    summary:
        'Mass and energy shape spacetime; objects follow paths through it.',
    detail:
        'In general relativity, gravity is described as the curvature of spacetime caused by mass and energy. Near Earth, Newtonian gravity is an excellent approximation for everyday motion.',
    application:
        'Satellite navigation accounts for relativistic clock offsets; orbital predictions use gravitational models.',
    movie: 'Interstellar',
    videos: [
      ConceptVideo(
        title: 'Entering the Wormhole',
        source: 'Interstellar · Paramount Movies',
        url: 'https://www.youtube.com/watch?v=u-ElPzExvPA',
      ),
      ConceptVideo(
        title: 'The Tesseract and Morse Code',
        source: 'Interstellar · Movieclips',
        url: 'https://www.youtube.com/watch?v=_qqql70wQhI',
      ),
    ],
  ),
  ScienceConcept(
    id: 'exoplanets',
    title: 'Finding other worlds',
    category: 'Space & Astronomy',
    summary:
        'Astronomers infer planets by measuring tiny changes in starlight and motion.',
    detail:
        'The transit method detects a small, repeating dip in a star’s brightness when a planet passes in front. Radial-velocity measurements track the star’s subtle wobble caused by the planet’s gravity.',
    application:
        'Space telescopes and ground observatories identify planets and estimate their sizes and orbits.',
    movie: 'Interstellar',
    videos: [
      ConceptVideo(
        title: 'Tidal Wave on Miller’s Planet',
        source: 'Interstellar · Paramount Movies',
        url: 'https://www.youtube.com/watch?v=60h6lpnSgck',
      ),
      ConceptVideo(
        title: 'A Plain ASCII Text File',
        source: 'The Martian · Clip.Cafe',
        url:
            'https://clip.cafe/the-martian-2015/uh-lets-see-this-isnt-a-jpeg-its-a-plain-ascii-text-file-i-dont-really-know-what-were-loo/',
      ),
    ],
  ),
  ScienceConcept(
    id: 'ai',
    title: 'Artificial intelligence',
    category: 'Artificial Intelligence',
    summary:
        'AI systems learn patterns from data and use them to make predictions or generate outputs.',
    detail:
        'Modern machine-learning systems optimize parameters against examples. Their fluent output does not by itself establish understanding, consciousness, or reliable knowledge.',
    application:
        'Assistive technology, image analysis, language translation, and scientific data processing.',
    movie: 'Her',
    videos: [
      ConceptVideo(
        title: 'The Real Test',
        source: 'Ex Machina · Movieclips',
        url: 'https://www.youtube.com/watch?v=Kbsi0KOunj8',
      ),
    ],
  ),
  ScienceConcept(
    id: 'quantum',
    title: 'Quantum mechanics',
    category: 'Quantum Mechanics',
    summary:
        'At very small scales, nature follows rules expressed through quantum states and probabilities.',
    detail:
        'Quantum mechanics predicts measurement outcomes with remarkable accuracy. Superposition describes a mathematical combination of possible states, not a way to send messages faster than light.',
    application:
        'Semiconductors, lasers, magnetic resonance imaging, and emerging quantum technologies.',
    movie: 'Ant-Man',
    videos: [
      ConceptVideo(
        title: 'Enter the Quantum Realm',
        source: 'Ant-Man and the Wasp: Quantumania · Marvel',
        url: 'https://www.youtube.com/watch?v=YjQnAnbLWVY',
      ),
    ],
  ),
  ScienceConcept(
    id: 'waves',
    title: 'Waves & signals',
    category: 'Electronics',
    summary: 'Waves transfer energy and information through space or a medium.',
    detail:
        'Frequency counts oscillations per second, wavelength measures the distance between repeating points, and wave speed links them: v = f × λ.',
    application:
        'Radio communication, medical ultrasound, music, and optical technologies.',
    movie: 'Contact',
    videos: [
      ConceptVideo(
        title: 'A Signal from Outer Space',
        source: 'Contact · Warner Bros.',
        url: 'https://www.youtube.com/watch?v=K8SeB2EgBrE',
      ),
      ConceptVideo(
        title: 'The Sonar Concept',
        source: 'The Dark Knight · Clip.Cafe',
        url: 'https://clip.cafe/the-dark-knight-2008/you-took-sonar-concept/',
      ),
    ],
  ),
  ScienceConcept(
    id: 'biotech',
    title: 'Biotechnology',
    category: 'Biotechnology',
    summary:
        'Living systems and biological tools can help solve practical problems.',
    detail:
        'Biotechnology applies cells, enzymes, and genetic information in carefully controlled research and applications. Real outcomes depend on biology, safety, and ethical oversight.',
    application:
        'Vaccines, diagnostic tests, fermentation, and crop improvement.',
    movie: 'Gattaca',
    videos: [
      ConceptVideo(
        title: 'Mr. DNA',
        source: 'Jurassic Park · Movieclips',
        url: 'https://www.youtube.com/watch?v=h58lRIVHhGc',
      ),
      ConceptVideo(
        title: 'CRISPR and Weaponized DNA',
        source: 'Rampage · Clip.Cafe',
        url: 'https://clip.cafe/rampage-2018/then-brother-got-sick-s1/',
      ),
      ConceptVideo(
        title: 'Healing Factor',
        source: 'The Wolverine · Movie Clip',
        url: 'https://www.youtube.com/watch?v=lqoMPzxk7II',
      ),
    ],
  ),
  ScienceConcept(
    id: 'robotics',
    title: 'Robots that sense and respond',
    category: 'Robotics',
    summary:
        'Robots combine sensors, control systems, and actuators to interact with their environment.',
    detail:
        'A robot can measure conditions with sensors, compare those readings with a target, and adjust its motors or other actuators. Real robots work within limits set by their sensors, power, software, and physical design.',
    application:
        'Industrial automation, assistive devices, medical tools, and planetary rovers.',
    movie: 'Big Hero 6',
    videos: [
      ConceptVideo(
        title: 'Jake Wakes Up in His Avatar Body',
        source: 'Avatar · JoBlo Movie Clips',
        url: 'https://www.youtube.com/watch?v=jkyNC2fvfVQ',
      ),
    ],
  ),
  ScienceConcept(
    id: 'time-dilation',
    title: 'Time and relativity',
    category: 'Time & Space',
    summary:
        'Motion and gravity affect how elapsed time compares between observers.',
    detail:
        'Special relativity predicts that clocks moving relative to an observer are measured to tick more slowly. General relativity predicts gravitational time dilation: clocks deeper in a gravitational field tick more slowly relative to clocks farther away.',
    application:
        'Satellite navigation systems account for both motion-related and gravitational clock offsets.',
    movie: 'Interstellar',
    videos: [
      ConceptVideo(
        title: 'Cooper Watches 23 Years of Messages',
        source: 'Interstellar · Paramount Movies',
        url: 'https://www.youtube.com/watch?v=xGrbLfi1VJ8',
      ),
    ],
  ),
];

const scenarios = <WhatIfScenario>[
  WhatIfScenario(
    id: 'earth-stop',
    question: 'What if Earth stopped rotating?',
    intro:
        'The consequences depend on how the stop happens. There is no realistic mechanism that could halt Earth instantly.',
    assumption:
        'For a thought experiment, imagine the solid planet stopped suddenly while the atmosphere and oceans initially kept moving.',
    steps: [
      'At the equator, the ground currently moves east at about 1,670 km/h because of rotation.',
      'The atmosphere and ocean would retain their momentum, creating catastrophic global winds and flows.',
      'Over time, a non-rotating Earth would have radically different day-night cycles and climate patterns.',
    ],
    conclusion:
        'An instantaneous stop would be disastrous; a gradual change over geological time would be a different scenario.',
  ),
  WhatIfScenario(
    id: 'light-speed',
    question: 'What if humans traveled near light speed?',
    intro:
        'Special relativity predicts that measurements of time and distance depend on relative motion.',
    assumption:
        'Consider a spacecraft traveling at a constant speed close to, but less than, the speed of light.',
    steps: [
      'The ship needs enormous energy as its speed approaches light speed.',
      'Travelers experience less elapsed time than observers on Earth for the same journey.',
      'Dust and radiation become serious engineering hazards at very high speed.',
    ],
    conclusion:
        'Relativistic travel is physically described, but accelerating a crewed spacecraft to such speeds is far beyond current engineering.',
  ),
  WhatIfScenario(
    id: 'gravity-gone',
    question: 'What if gravity disappeared?',
    intro:
        'Gravity is not a switch we know how to turn off; this is a deliberately impossible thought experiment.',
    assumption:
        'Imagine gravitational attraction vanished everywhere at once while other physical laws remained unchanged.',
    steps: [
      'Earth would no longer hold the Moon or artificial satellites in their present orbits.',
      'The atmosphere and oceans would no longer be bound to the planet.',
      'Stars and planets depend on gravity, so their long-term structure would change dramatically.',
    ],
    conclusion:
        'Without gravity, familiar structures from solar systems to stars could not persist as they do now.',
  ),
  WhatIfScenario(
    id: 'moon-gone',
    question: 'What if the Moon disappeared?',
    intro:
        'Earth would continue orbiting the Sun, but an important influence on tides and long-term rotation would be gone.',
    assumption:
        'The Moon vanishes instantly without transferring momentum to Earth or the Sun.',
    steps: [
      'Solar tides would remain, but the familiar lunar tide cycle would be much weaker.',
      'Earth’s axial tilt could vary more over long periods without the Moon’s stabilizing influence.',
      'Many ecosystems adapted to lunar light and tides would experience a major change.',
    ],
    conclusion:
        'Life would not instantly end, but Earth’s coastlines, ecosystems, and long-term climate history would differ.',
  ),
  WhatIfScenario(
    id: 'mars-home',
    question: 'What if humans lived on Mars?',
    intro:
        'Mars is a real destination for robotic exploration, but a human settlement would face major environmental challenges.',
    assumption:
        'Assume a small, supplied research settlement with pressurized habitats and reliable power.',
    steps: [
      'Residents need shielding from radiation, pressure control, water, oxygen, and dependable power.',
      'Low gravity and isolation could affect health; their long-term human effects need more research.',
      'Local resources may help, but extracting and processing them requires energy and robust equipment.',
    ],
    conclusion:
        'A Mars outpost is a difficult engineering and medical challenge, not a self-sustaining city available today.',
  ),
];

const experiments = <Experiment>[
  Experiment(
    id: 'paper-helicopter',
    title: 'Paper helicopter',
    objective:
        'Explore how air resistance and rotor shape affect falling motion.',
    materials: ['Paper', 'Scissors', 'Paper clip', 'Ruler'],
    procedure: [
      'Cut a paper strip and make two short cuts down from its top to form rotor blades.',
      'Fold each blade in opposite directions and fold the lower section into a narrow stem.',
      'Attach a paper clip to the stem, drop it from a safe, consistent height, and time the fall.',
      'Change one feature at a time, such as blade length, and compare several trials.',
    ],
    explanation:
        'As the paper falls, air pushes against the angled blades and makes the helicopter spin. Drag slows its downward motion.',
    observation:
        'Different blade sizes and masses can change spin rate and fall time. Repeat trials to reduce timing variation.',
    safety:
        'Use scissors carefully and drop the paper helicopter away from faces and fragile objects.',
  ),
  Experiment(
    id: 'light-spectrum',
    title: 'Make a rainbow with water',
    objective: 'Observe how white light separates into colors.',
    materials: [
      'Clear glass of water',
      'White paper',
      'Sunlight or a flashlight',
    ],
    procedure: [
      'Place the glass near a light source and set white paper where light exits the glass.',
      'Adjust the angle and distance until a colored band appears on the paper.',
      'Try changing the glass position while keeping the light source constant.',
    ],
    explanation:
        'Refraction bends light as it enters and leaves water. Different wavelengths bend by slightly different amounts.',
    observation:
        'With the right geometry, the projected light separates into a spectrum of colors.',
    safety:
        'Never look directly at the Sun or aim concentrated sunlight into anyone’s eyes.',
  ),
  Experiment(
    id: 'static-charge',
    title: 'Static charge and paper',
    objective: 'Investigate electrostatic attraction using everyday materials.',
    materials: ['Small paper pieces', 'Balloon or plastic ruler', 'Dry cloth'],
    procedure: [
      'Tear paper into small pieces and place them on a dry tabletop.',
      'Rub the balloon or ruler with a dry cloth for several seconds.',
      'Bring it near the paper without touching and observe what happens.',
    ],
    explanation:
        'Rubbing transfers electric charge. A charged object can rearrange charges in nearby neutral paper, creating a net attraction.',
    observation:
        'Light paper pieces may jump toward the charged object and later fall away as charge redistributes.',
    safety:
        'Keep balloons and small paper pieces away from infants; do not use near sensitive electronics.',
  ),
];
