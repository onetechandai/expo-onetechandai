import '../models/vision_app_model.dart';

/// Bundled fallback. Shown when the app is built without API credentials, or
/// when the network fails and nothing is cached yet.
///
/// Keep this in step with admin before the exhibition — it is what visitors
/// see if the venue WiFi drops.
class OfflineCatalog {
  OfflineCatalog._();

  static const List<VisionApp> items = [
    VisionApp(
      id: 'offline-01',
      product: 'Ventura',
      title: 'Turn your idea into a venture',
      description:
          'Shape an early idea around a real customer problem and leave with '
          'practical first steps you can act on the same week.',
      points: ['Problem framing', 'Interview script', 'Your first three steps'],
      logoUrl: '',
      sortOrder: 0,
      username: 'demo',
      password: 'venture26',
      url: '',
    ),
    VisionApp(
      id: 'offline-02',
      product: 'Employee Management',
      title: 'Organise your startup team',
      description:
          'Explore a simple people dashboard, assign work and track daily '
          'attendance across a small team.',
      points: ['People dashboard', 'Task assignment', 'Attendance log'],
      logoUrl: '',
      sortOrder: 1,
      username: 'hr_demo',
      password: 'team26',
      url: '',
    ),
    VisionApp(
      id: 'offline-03',
      product: 'DrOnline247.pk',
      title: 'Explore online healthcare',
      description:
          'Walk through a simulated consultation booking, from choosing a '
          'service to leaving a review.',
      points: ['Service selection', 'Slot booking', 'Consultation review'],
      logoUrl: '',
      sortOrder: 2,
      username: 'patient',
      password: 'care26',
      url: '',
    ),
    VisionApp(
      id: 'offline-04',
      product: 'LMS Courses',
      title: 'Build skills for your next job',
      description:
          'Preview a practical management lesson and test your understanding '
          'with a quick quiz.',
      points: ['Sample lesson', 'Quick quiz', 'Progress tracking'],
      logoUrl: '',
      sortOrder: 3,
      username: 'student',
      password: 'learn26',
      url: '',
    ),
    VisionApp(
      id: 'offline-05',
      product: 'Quantum Simulator',
      title: 'Run your first quantum experiment',
      description:
          'Build intuition with a guided two-qubit circuit and watch how '
          'measurement changes the outcome.',
      points: ['Two-qubit circuit', 'Live measurement', 'Guided notes'],
      logoUrl: '',
      sortOrder: 4,
      username: '',
      password: '',
      url: '',
    ),
    VisionApp(
      id: 'offline-06',
      product: 'One-Wise',
      title: 'Give your ideas an audience',
      description:
          'Explore thoughtful publishing and prepare your own article draft '
          'from a blank page.',
      points: ['Draft editor', 'Publishing flow', 'Audience preview'],
      logoUrl: '',
      sortOrder: 5,
      username: 'writer',
      password: 'wise26',
      url: '',
    ),
    VisionApp(
      id: 'offline-07',
      product: 'Noorvay',
      title: 'Start your content creation journey',
      description:
          'Turn an interest into a clear creative brief with a defined '
          'audience and an opening hook.',
      points: ['Creative brief', 'Audience picker', 'Opening hook'],
      logoUrl: '',
      sortOrder: 6,
      username: '',
      password: '',
      url: '',
    ),
    VisionApp(
      id: 'offline-08',
      product: 'SEO Module',
      title: 'Learn how websites get discovered',
      description:
          'Investigate a sample site audit, spot a real issue and complete a '
          'short learning challenge.',
      points: ['Sample audit', 'Spot the issue', 'Challenge task'],
      logoUrl: '',
      sortOrder: 7,
      username: 'seo_demo',
      password: 'rank26',
      url: '',
    ),
  ];
}
