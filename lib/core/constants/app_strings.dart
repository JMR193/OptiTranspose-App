// Core app string constants
class AppStrings {
  static const String appName = 'OptiTranspose';
  static const String optiBotName = 'OptiBot';
  static const String tagline = 'Your AI Optometry Teacher';

  // Navigation
  static const String navHome = 'Home';
  static const String navCalculator = 'Calculator';
  static const String navLearn = 'Learn';
  static const String navQuiz = 'Quiz';
  static const String navProgress = 'Progress';

  // Calculator Modes
  static const String modeSimple = 'Simple Transposition';
  static const String modeToric = 'Toric Transposition';
  static const String modeSE = 'Spherical Equivalent';
  static const String modeOblique = 'Oblique Cylinders';
  static const String modeVertex = 'Vertex Distance';
  static const String modeCL = 'Contact Lens Power';
  static const String modeNearAdd = 'Near Addition';

  // Prescription labels
  static const String sphere = 'Sphere (D)';
  static const String cylinder = 'Cylinder (D)';
  static const String axis = 'Axis (°)';
  static const String add = 'Add (D)';
  static const String vertexDistance = 'Vertex Distance (mm)';

  // Results
  static const String transposeResult = 'Transposed Result';
  static const String showSteps = 'Show Steps';
  static const String hideSteps = 'Hide Steps';
  static const String viewOpticalCross = 'View Optical Cross';
  static const String copyResult = 'Copy Result';

  // OptiBot
  static const String optibotGreeting =
      "Hi! I'm OptiBot 👋 your AI optometry teacher. I'm here to help you master transposition. Ask me anything, or say 'test me' to start a quiz!";
  static const String optibotPlaceholder = 'Ask OptiBot anything...';
  static const String optibotThinking = 'OptiBot is thinking...';

  // Quiz
  static const String quizFree = 'Free Practice';
  static const String quizTopic = 'Topic Focus';
  static const String quizTimed = 'Timed Challenge';
  static const String quizStepByStep = 'Step-by-Step';
  static const String quizMCQ = 'Multiple Choice';
  static const String quizIdentifyError = 'Identify the Error';
  static const String quizClinical = 'Clinical Scenario';

  // Daily
  static const String dailyTask = "Today's Challenge";
  static const String streak = 'Day Streak';
  static const String dailyComplete = 'Session Complete! 🎉';
  static const String keepStreakAlive = 'Keep your streak alive!';

  // Gamification
  static const String xpPoints = 'XP';
  static const String level = 'Level';
  static const String badges = 'Badges';
  static const String achievements = 'Achievements';

  // Levels
  static const List<String> levelNames = [
    'Student',
    'Intern',
    'Junior Optometrist',
    'Clinical Optometrist',
    'Senior Practitioner',
    'Master Optometrist',
  ];

  // Error messages
  static const String invalidSphere = 'Sphere must be between -30.00 and +30.00';
  static const String invalidCylinder = 'Cylinder must be between -10.00 and +10.00';
  static const String invalidAxis = 'Axis must be between 1° and 180°';

  // Steps - Simple Transposition
  static const String step1Title = 'Step 1: New Sphere';
  static const String step1Rule = 'Algebraically add the original sphere and cylinder powers.';
  static const String step2Title = 'Step 2: New Cylinder';
  static const String step2Rule = 'Change the sign of the cylinder (+ becomes −, or − becomes +).';
  static const String step3Title = 'Step 3: New Axis';
  static const String step3Rule = 'Rotate the axis by 90°. If axis ≤ 90°, add 90°. If axis > 90°, subtract 90°.';
}
