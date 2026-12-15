import '../models/learning_content.dart'; // Typed classes describing movies, concepts, and quiz content.

/// Curated recent releases that stay available if the live website feed is
/// missing them or the device is offline. Live website records take priority.
const recentMovies = <Movie>[
  Movie(
    id: 'project-hail-mary-2026',
    title: 'Project Hail Mary',
    year: 2026,
    genre: 'Science Fiction, Space',
    director: 'Phil Lord and Christopher Miller',
    tagline: 'A lone astronaut investigates why distant stars are dimming.',
    description:
        'A science teacher wakes aboard a spacecraft with no memory of his mission and must investigate a threat to the Sun.',
    science:
        'Stellar astrophysics, astrobiology, orbital mechanics, and life-support engineering.',
    getsRight:
        'The story treats space travel as a problem of navigation, energy, observation, and survival rather than effortless movement.',
    getsWrong:
        'Astrophage and the organism-based interstellar propulsion in the story are fictional; no known organism can consume a star’s energy or provide this propulsion.',
    accuracyMovie:
        'The film imagines a microorganism that dims stars and can be used as a fuel source for interstellar travel.',
    accuracyReality:
        'Astronomers do observe stars whose brightness changes, but no known life form extracts a star’s energy this way. Real spacecraft rely on chemical, electric, or other engineered propulsion, and interstellar travel remains far beyond current capabilities.',
    concepts: ['Astrophysics', 'Astrobiology', 'Spaceflight', 'Life support'],
    scientificConcepts: [
      MovieScienceNote(
        name: 'Stellar brightness',
        explanation:
            'Stars vary in brightness for many known reasons, including pulsation, eclipsing companions, and material between the star and observer. A change alone is not evidence of life.',
      ),
      MovieScienceNote(
        name: 'Interstellar navigation',
        explanation:
            'A spacecraft crossing between stars must manage long travel times, radiation, energy, communication delays, and precise navigation.',
      ),
      MovieScienceNote(
        name: 'Astrobiology',
        explanation:
            'Astrobiology studies how life might arise and be detected. No extraterrestrial life has yet been confirmed.',
      ),
    ],
    relatedMovieIds: ['the-martian', 'interstellar', 'arrival'],
    poster: '🚀',
    posterUrl: 'https://m.media-amazon.com/images/M/MV5BNTkwNzJiYTctNzI3NC00NjE1LTlhYjktY2Q5MTdmMWFmNzcxXkEyXkFqcGc%40._V1_QL75_UX5530_.jpg',
    color: 0xFF31506B,
  ),
  Movie(
    id: 'mickey-17-2025',
    title: 'Mickey 17',
    year: 2025,
    genre: 'Science Fiction, Biology',
    director: 'Bong Joon Ho',
    tagline:
        'A worker is repeatedly printed for a hazardous off-world mission.',
    description:
        'A human “expendable” is sent on dangerous work during a colonization mission and is regenerated after dying.',
    science:
        'Human biology, cryobiology, memory, identity, and planetary environments.',
    getsRight:
        'Extreme environments require careful life support, and biological systems can be damaged by cold, radiation, and pressure.',
    getsWrong:
        'Printing a complete replacement human with the original person’s memories is fictional technology.',
    accuracyMovie:
        'The story proposes a machine that reconstructs a person and restores a complete memory record after death.',
    accuracyReality:
        'Human cells and tissues can sometimes be preserved for research or medical use, but current cryopreservation cannot revive a whole person. Cloning would not copy a person’s memories, experiences, or consciousness.',
    concepts: ['Human biology', 'Cryobiology', 'Memory', 'Space colonization'],
    scientificConcepts: [
      MovieScienceNote(
        name: 'Cryopreservation',
        explanation:
            'Cooling can slow biological processes, but ice formation and chemical changes can damage cells. Preserving and reviving an entire human is not currently possible.',
      ),
      MovieScienceNote(
        name: 'Memory and identity',
        explanation:
            'Memories depend on complex changes across living neural networks. There is no demonstrated method to copy a person’s memories into a new body.',
      ),
      MovieScienceNote(
        name: 'Off-world habitats',
        explanation:
            'A real settlement would need pressure control, radiation protection, dependable power, water, and medical support.',
      ),
    ],
    relatedMovieIds: ['the-martian', 'gattaca', 'interstellar'],
    poster: '🧬',
    posterUrl: 'https://s3.amazonaws.com/nightjarprod/content/uploads/sites/130/2024/01/15104623/MKY17_VERT_TSR_2764x4096_DOM_NIRD_REV-scaled.jpg',
    color: 0xFF475365,
  ),
  Movie(
    id: 'the-electric-state-2025',
    title: 'The Electric State',
    year: 2025,
    genre: 'Science Fiction, Artificial Intelligence',
    director: 'Anthony and Joe Russo',
    tagline: 'A teenager and a robot cross a retro-futuristic America.',
    description:
        'In an alternate 1990s, a teenager travels with a robot companion through a world changed by a conflict involving robots.',
    science:
        'Robotics, artificial intelligence, human-computer interaction, and autonomy.',
    getsRight:
        'Robots combine sensors, software, power, and actuators, and their capabilities depend on the systems engineers build.',
    getsWrong:
        'The film’s independent, human-like robot society and general-purpose understanding remain speculative.',
    accuracyMovie:
        'Robots are shown with broad autonomy, human-level social behavior, and flexible understanding across many situations.',
    accuracyReality:
        'Today’s robots can perform impressive but bounded tasks. They do not have established evidence of human-like consciousness, and they still rely on limited sensors, programmed objectives, and human-designed systems.',
    concepts: ['Robotics', 'Artificial intelligence', 'Sensors', 'Autonomy'],
    scientificConcepts: [
      MovieScienceNote(
        name: 'Robotic perception',
        explanation:
            'A robot estimates its surroundings from sensors such as cameras, radar, and touch. Each sensor has blind spots and uncertainty.',
      ),
      MovieScienceNote(
        name: 'Artificial intelligence',
        explanation:
            'AI can recognize patterns and generate useful outputs, but fluent behavior does not establish human-like understanding or consciousness.',
      ),
      MovieScienceNote(
        name: 'Autonomy and safety',
        explanation:
            'Robots that act without direct control need clear limits, reliable sensing, and ways for people to interrupt or correct them.',
      ),
    ],
    relatedMovieIds: ['her', 'big-hero-6', 'i-robot'],
    poster: '🤖',
    posterUrl: 'https://assets.gadgets360cdn.com/pricee/assets/product/202501/The_Electric_State_Poster_1_1735897400.jpg',
    color: 0xFF385A73,
  ),
  Movie(
    id: 'fantastic-four-first-steps-2025',
    title: 'The Fantastic Four: First Steps',
    year: 2025,
    genre: 'Science Fiction, Superhero',
    director: 'Matt Shakman',
    tagline: 'A retro-futuristic team faces a threat from deep space.',
    description:
        'A team with extraordinary abilities works together to protect Earth from a cosmic threat.',
    science:
        'Radiation, genetics, space environments, and planetary-scale hazards.',
    getsRight:
        'High-energy radiation and extreme space environments can pose serious risks to living organisms.',
    getsWrong:
        'Radiation does not provide a known way to gain controlled superhuman abilities; it can damage cells and DNA.',
    accuracyMovie:
        'The characters’ unusual powers are associated with exposure to cosmic conditions.',
    accuracyReality:
        'Cosmic rays and other ionizing radiation can break chemical bonds and damage biological tissue. They do not selectively create useful, stable superpowers.',
    concepts: ['Cosmic rays', 'Radiation biology', 'Genetics', 'Space hazards'],
    scientificConcepts: [
      MovieScienceNote(
        name: 'Cosmic radiation',
        explanation:
            'Energetic particles from space interact with matter and can damage cells. Spacecraft and crews need shielding and exposure monitoring.',
      ),
      MovieScienceNote(
        name: 'Mutation',
        explanation:
            'Mutations are changes in genetic material. Radiation can increase damage, but most mutations are not targeted or beneficial.',
      ),
      MovieScienceNote(
        name: 'Planetary hazards',
        explanation:
            'A threat to a planet can involve enormous energy and complex effects on its atmosphere, climate, and ecosystems.',
      ),
    ],
    relatedMovieIds: ['interstellar', 'arrival', 'project-hail-mary-2026'],
    poster: '🌠',
    posterUrl: 'https://images.flickdirect.com/movies/fantastic-four-mcu/fantastic-four-mcu-poster.jpg',
    color: 0xFF6A4F77,
  ),
];
