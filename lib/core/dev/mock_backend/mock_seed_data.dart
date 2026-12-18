import '../dev_credentials.dart';

/// Static development dataset, shaped exactly like the Supabase tables the
/// app reads. Timestamps are relative to "now" so live/upcoming items stay
/// current on every launch.
///
/// To change what the app shows in development mode, edit this file only.
class MockSeedData {
  MockSeedData._();

  static const uid = DevCredentials.userId;

  /// Public sample media (Flutter docs / W3C) so players and the PDF viewer
  /// have something real to open. Playback needs internet; the data does not.
  static const sampleVideoUrl =
      'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4';
  static const samplePdfUrl =
      'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf';

  static Map<String, List<Map<String, dynamic>>> build() {
    final now = DateTime.now().toUtc();
    String at(Duration d) => now.add(d).toIso8601String();
    String day(int offsetDays) {
      final d = now.add(Duration(days: offsetDays));
      return '${d.year.toString().padLeft(4, '0')}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
    }

    final courses = _courses(at);
    final curriculum = _curriculum(courses);

    return {
      'profiles': [
        {
          'id': 'profile-$uid',
          'user_id': uid,
          'full_name': DevCredentials.name,
          'email': null,
          'phone': '+91${DevCredentials.phone}',
          'city': 'Jaipur',
          'state': 'Rajasthan',
          'country': 'IN',
          'goal': 'JEE',
          'avatar_url': null,
          'school_id': 'school-1',
          'class_level': DevCredentials.classLevel,
          'target_exam': DevCredentials.targetExam,
          'father_name': 'Rakesh Sharma',
          'parent_phone': '+919876543210',
          'roll_number': 'VID-2027-0001',
          'batch_id': 'batch-jee-a',
          'batch_label': 'JEE 2027 - Batch A',
          'centre_id': 'centre-jaipur',
          'onboarding_completed': true,
          'created_at': at(const Duration(days: -60)),
        },
      ],
      'user_roles': [
        {'id': 'role-1', 'user_id': uid, 'role': 'student'},
      ],
      'course_batches': [
        {'id': 'batch-jee-a', 'name': 'JEE 2027 - Batch A'},
      ],
      'centres': [
        _centre('centre-jaipur', 'Jaipur', 'Malviya Nagar'),
        _centre('centre-kota', 'Kota', 'Indra Vihar'),
        _centre('centre-delhi', 'New Delhi', 'Rajendra Place'),
        _centre('centre-indore', 'Indore', 'Vijay Nagar'),
      ],
      'schools': [
        {'id': 'school-1', 'name': 'Vidhigya Public School', 'is_active': true},
        {'id': 'school-2', 'name': 'Sunrise Senior Secondary', 'is_active': true},
        {'id': 'school-3', 'name': 'Green Valley Academy', 'is_active': true},
      ],
      'courses': courses,
      ...curriculum,
      'enrollments': [
        _enrollment('enr-1', 'c-jee', 46, at(const Duration(hours: -3)),
            at(const Duration(days: -45))),
        _enrollment('enr-2', 'c-jee-crash', 72, at(const Duration(days: -1)),
            at(const Duration(days: -30))),
        _enrollment('enr-3', 'c-boards', 18, at(const Duration(days: -4)),
            at(const Duration(days: -20))),
      ],
      'course_reviews': [
        _review('rev-1', 'c-jee', 5,
            'Concepts are explained very clearly. The DPPs are excellent.',
            at(const Duration(days: -6))),
        _review('rev-2', 'c-jee', 4,
            'Great faculty and well-structured lectures.',
            at(const Duration(days: -12))),
        _review('rev-3', 'c-neet', 5,
            'Biology notes are concise and exam-focused.',
            at(const Duration(days: -9))),
        _review('rev-4', 'c-jee-crash', 5,
            'Perfect for quick revision before the exam.',
            at(const Duration(days: -3))),
      ],
      'live_classes': _liveClasses(at),
      'live_class_attendance': [
        {
          'id': 'att-1',
          'user_id': uid,
          'live_class_id': 'live-done-1',
          'class_id': 'live-done-1',
          'status': 'joined',
          'joined_at': at(const Duration(days: -1, hours: -2)),
        },
      ],
      'live_class_messages': [
        {
          'id': 'msg-1',
          'class_id': 'live-now',
          'user_id': 'teacher-1',
          'display_name': 'Dr. Anil Mehta',
          'is_teacher': true,
          'message': 'Welcome everyone! We will start with a quick recap.',
          'created_at': at(const Duration(minutes: -18)),
        },
        {
          'id': 'msg-2',
          'class_id': 'live-now',
          'user_id': 'student-2',
          'display_name': 'Priya',
          'is_teacher': false,
          'message': 'Good evening sir!',
          'created_at': at(const Duration(minutes: -17)),
        },
      ],
      'tests': _tests(at),
      'test_questions': _testQuestions(),
      'test_attempts': [
        // Submitted attempts; graded on startup by the mock RPC layer.
        {
          'id': 'att-kinematics',
          'user_id': uid,
          'test_id': 't-kinematics',
          'test_name': 'Kinematics - Part Test',
          'status': 'submitted',
          'started_at': at(const Duration(days: -5, minutes: -40)),
          'attempted_at': at(const Duration(days: -5)),
          'submitted_at': at(const Duration(days: -5)),
          'created_at': at(const Duration(days: -5, minutes: -40)),
          'time_spent_seconds': 1980,
          'answers': {
            'q-kin-1': {'selected': 1},
            'q-kin-2': {'selected': 2},
            'q-kin-3': {'selected': 0},
            'q-kin-4': {'selected': '20'},
          },
          'question_statuses': {},
          'percentile': 86.4,
        },
        {
          'id': 'att-chem-weekly',
          'user_id': uid,
          'test_id': 't-chem-weekly',
          'test_name': 'Chemistry Weekly Review Test',
          'status': 'submitted',
          'started_at': at(const Duration(days: -2, minutes: -30)),
          'attempted_at': at(const Duration(days: -2)),
          'submitted_at': at(const Duration(days: -2)),
          'created_at': at(const Duration(days: -2, minutes: -30)),
          'time_spent_seconds': 1500,
          'answers': {
            'q-chem-1': {'selected': 2},
            'q-chem-2': {'selected': 1},
            'q-chem-4': {'selected': 3},
          },
          'question_statuses': {},
          'percentile': 74.2,
        },
      ],
      'test_assignments': [
        {
          'id': 'assign-1',
          'user_id': uid,
          'test_id': 't-jee-full-1',
          'is_active': true,
        },
      ],
      'test_reattempt_requests': <Map<String, dynamic>>[],
      'study_sessions': [
        for (final offset in [0, -1, -2, -3, -4, -5, -7, -8, -10, -11, -13])
          {
            'id': 'study${-offset}',
            'user_id': uid,
            'session_date': day(offset),
            'minutes_studied': 45 + ((-offset * 17) % 70),
          },
      ],
      'lesson_progress': [
        {
          'id': 'lp-1',
          'user_id': uid,
          'lesson_id': 'lesson-c-jee-1-1',
          'course_id': 'c-jee',
          'lesson_title': 'Introduction to Vectors',
          'last_watched_at': at(const Duration(hours: -3)),
        },
        {
          'id': 'lp-2',
          'user_id': uid,
          'lesson_id': 'lesson-c-jee-1-2',
          'course_id': 'c-jee',
          'lesson_title': 'Motion in One Dimension',
          'last_watched_at': at(const Duration(days: -1)),
        },
      ],
      'subtopic_video_progress': [
        for (final videoId in [
          'v-c-jee-physics-1-1',
          'v-c-jee-physics-1-2',
          'v-c-jee-physics-2-1',
          'v-c-jee-chemistry-1-1',
        ])
          {
            'id': 'svp-$videoId',
            'user_id': uid,
            'video_id': videoId,
            'course_id': 'c-jee',
            'is_completed': true,
            'watch_time_seconds': 1800,
            'last_accessed_at': at(const Duration(days: -2)),
          },
      ],
      'notifications': _notifications(at),
      'landing_hero_banners': <Map<String, dynamic>>[],
      'books': _books(),
      'module_packs': _modulePacks(),
      'site_pages': [
        {
          'id': 'page-privacy',
          'slug': 'privacy',
          'title': 'Privacy Policy',
          'content_html': _privacyHtml,
          'updated_at': at(const Duration(days: -14)),
        },
        {
          'id': 'page-terms',
          'slug': 'terms',
          'title': 'Terms of Service',
          'content_html': _termsHtml,
          'updated_at': at(const Duration(days: -14)),
        },
      ],
      'avatars': <Map<String, dynamic>>[],
      ..._coursePlayerContent(),
    };
  }

  // ── Courses ──────────────────────────────────────────────────────────────

  static List<Map<String, dynamic>> _courses(String Function(Duration) at) {
    Map<String, dynamic> course({
      required String id,
      required String name,
      required String subject,
      required String educator,
      required String exam,
      required String level,
      required num price,
      num? originalPrice,
      int discount = 0,
      String? badge,
      bool featured = false,
      required int sortOrder,
      required List<String> subjects,
      required String shortDescription,
      int enrolled = 0,
      int lessons = 0,
      int hours = 0,
      double rating = 4.6,
      String durationLabel = '12 Months',
    }) {
      return {
        'id': id,
        'slug': id,
        'name': name,
        'description': shortDescription,
        'subject': subject,
        'educator_name': educator,
        'level': level,
        'target_exam': exam,
        'thumbnail_url': null,
        'price': price,
        'original_price': originalPrice,
        'discount_percent': discount,
        'rating': rating,
        'total_enrolled': enrolled,
        'total_lessons': lessons,
        'duration_hours': hours,
        'tags': [exam, ...subjects],
        'badge': badge,
        'is_featured': featured,
        'is_published': true,
        'what_youll_learn': [
          'Complete syllabus coverage with concept-first lectures',
          'Daily practice problems with detailed solutions',
          'Chapter-wise and full-syllabus tests with analysis',
          'Doubt-solving sessions with expert faculty',
        ],
        'requirements': [
          'A smartphone or laptop with internet',
          'Notebook for practice and formula sheets',
        ],
        'sort_order': sortOrder,
        'short_description': shortDescription,
        'education_level': level,
        'duration_label': durationLabel,
        'mode': 'Online',
        'language': 'Hinglish',
        'subjects_covered': subjects,
        'description_html':
            '<p>$shortDescription</p><ul><li>Live and recorded lectures</li>'
            '<li>Study material (PDF)</li><li>Regular tests and analysis</li></ul>',
        'included_services': [
          'Live Classes',
          'Recorded Lectures',
          'Study Material',
          'Test Series',
        ],
        'centre_id': null,
        'is_global': true,
        'end_date': at(const Duration(days: 365)),
        'created_at': at(Duration(days: -90 + sortOrder)),
      };
    }

    return [
      course(
        id: 'c-jee',
        name: 'JEE Main & Advanced 2027 - Complete Course',
        subject: 'Physics, Chemistry, Mathematics',
        educator: 'Vidhigya Expert Faculty',
        exam: 'IIT-JEE',
        level: 'Class 12',
        price: 24999,
        originalPrice: 34999,
        discount: 29,
        badge: 'Bestseller',
        featured: true,
        sortOrder: 1,
        subjects: const ['Physics', 'Chemistry', 'Mathematics'],
        shortDescription:
            'Two-year structured programme for JEE Main and Advanced with '
            'live classes, recorded lectures and a full test series.',
        enrolled: 12480,
        lessons: 420,
        hours: 680,
        rating: 4.8,
      ),
      course(
        id: 'c-neet',
        name: 'NEET 2027 - Complete Course',
        subject: 'Physics, Chemistry, Biology',
        educator: 'Vidhigya Medical Faculty',
        exam: 'NEET',
        level: 'Class 12',
        price: 22999,
        originalPrice: 31999,
        discount: 28,
        badge: 'Popular',
        featured: true,
        sortOrder: 2,
        subjects: const ['Physics', 'Chemistry', 'Biology'],
        shortDescription:
            'NCERT-aligned NEET preparation with daily practice, revision '
            'notes and all-India mock tests.',
        enrolled: 9860,
        lessons: 390,
        hours: 610,
        rating: 4.7,
      ),
      course(
        id: 'c-found',
        name: 'Pre-Foundation Class 9 & 10',
        subject: 'Science, Mathematics',
        educator: 'Vidhigya Foundation Team',
        exam: 'Pre Foundation',
        level: 'Class 10',
        price: 14999,
        originalPrice: 19999,
        discount: 25,
        sortOrder: 3,
        subjects: const ['Science', 'Mathematics'],
        shortDescription:
            'Build strong fundamentals for Olympiads, NTSE and future JEE/NEET '
            'preparation.',
        enrolled: 4210,
        lessons: 240,
        hours: 320,
        rating: 4.6,
      ),
      course(
        id: 'c-boards',
        name: 'Class 12 Boards - Science',
        subject: 'Physics, Chemistry, Mathematics, Biology',
        educator: 'Vidhigya Board Experts',
        exam: 'Boards',
        level: 'Class 12',
        price: 9999,
        originalPrice: 12999,
        discount: 23,
        sortOrder: 4,
        subjects: const ['Physics', 'Chemistry', 'Mathematics', 'Biology'],
        shortDescription:
            'CBSE board-focused course with chapter notes, sample papers and '
            'answer-writing practice.',
        enrolled: 5320,
        lessons: 260,
        hours: 300,
        rating: 4.5,
        durationLabel: '8 Months',
      ),
      course(
        id: 'c-jee-crash',
        name: 'JEE Physics Crash Course',
        subject: 'Physics',
        educator: 'Dr. Anil Mehta',
        exam: 'IIT-JEE',
        level: 'Class 12',
        price: 0,
        badge: 'Free',
        sortOrder: 5,
        subjects: const ['Physics'],
        shortDescription:
            'Free high-yield Physics revision for JEE Main - formulas, '
            'shortcuts and solved PYQs.',
        enrolled: 20450,
        lessons: 40,
        hours: 36,
        rating: 4.9,
        durationLabel: '6 Weeks',
      ),
      course(
        id: 'c-neet-bio',
        name: 'NEET Biology Revision Series',
        subject: 'Biology',
        educator: 'Dr. Kavita Rao',
        exam: 'NEET',
        level: 'Class 12',
        price: 0,
        badge: 'Free',
        sortOrder: 6,
        subjects: const ['Biology'],
        shortDescription:
            'Free chapter-wise NCERT Biology revision with one-shot lectures.',
        enrolled: 15890,
        lessons: 32,
        hours: 30,
        rating: 4.8,
        durationLabel: '6 Weeks',
      ),
    ];
  }

  static const _topicsBySubject = <String, List<String>>{
    'Physics': ['Kinematics', 'Laws of Motion', 'Work, Energy and Power'],
    'Chemistry': ['Mole Concept', 'Atomic Structure', 'Chemical Bonding'],
    'Mathematics': ['Sets and Functions', 'Limits and Continuity', 'Differentiation'],
    'Biology': ['Cell: The Unit of Life', 'Plant Kingdom', 'Human Physiology'],
    'Science': ['Motion', 'Matter in Our Surroundings', 'Life Processes'],
  };

  static const _subjectColors = <String, String>{
    'Physics': '#193F8F',
    'Chemistry': '#08BD80',
    'Mathematics': '#F7892B',
    'Biology': '#7C3AED',
    'Science': '#0EA5E9',
  };

  static Map<String, List<Map<String, dynamic>>> _curriculum(
    List<Map<String, dynamic>> courses,
  ) {
    final subjects = <Map<String, dynamic>>[];
    final topics = <Map<String, dynamic>>[];
    final videos = <Map<String, dynamic>>[];
    final pdfs = <Map<String, dynamic>>[];
    final subtopics = <Map<String, dynamic>>[];

    for (final course in courses) {
      final courseId = course['id'] as String;
      final names = (course['subjects_covered'] as List).cast<String>();
      for (var s = 0; s < names.length; s++) {
        final subjectName = names[s];
        final subjectId = 's-$courseId-${subjectName.toLowerCase()}';
        subjects.add({
          'id': subjectId,
          'course_id': courseId,
          'name': subjectName,
          'icon': null,
          'color': _subjectColors[subjectName],
          'position': s + 1,
        });

        final topicNames = _topicsBySubject[subjectName] ?? const ['Basics'];
        for (var t = 0; t < topicNames.length; t++) {
          final topicName = topicNames[t];
          final topicId = 't-$courseId-${subjectName.toLowerCase()}-${t + 1}';
          topics.add({
            'id': topicId,
            'course_id': courseId,
            'subject_id': subjectId,
            'name': topicName,
            'position': t + 1,
          });

          for (var v = 1; v <= 2; v++) {
            final subtopicId = 'st-$topicId-$v';
            final label = v == 1 ? 'Concept Lecture' : 'Problem Solving';
            subtopics.add({'id': subtopicId, 'topic_id': topicId, 'name': label});
            videos.add({
              'id': 'v-$courseId-${subjectName.toLowerCase()}-${t + 1}-$v',
              'course_id': courseId,
              'subtopic_id': subtopicId,
              'topic_id': topicId,
              'subtopic_label': label,
              'title': v == 1
                  ? '$topicName - Lecture ${t + 1}'
                  : '$topicName - Solved Examples',
              'youtube_url': sampleVideoUrl,
              'youtube_video_id': null,
              'thumbnail_url': null,
              'duration_label': v == 1 ? '48 min' : '35 min',
              'description': 'Covers the key ideas of $topicName with examples.',
              'position': v,
              'is_preview': t == 0 && v == 1,
            });
          }

          pdfs.add({
            'id': 'pdf-$topicId-notes',
            'course_id': courseId,
            'subtopic_id': 'st-$topicId-1',
            'topic_id': topicId,
            'subtopic_label': 'Concept Lecture',
            'title': '$topicName - Class Notes',
            'file_url': samplePdfUrl,
            'file_size_kb': 820,
            'position': 1,
          });
          pdfs.add({
            'id': 'pdf-$topicId-dpp',
            'course_id': courseId,
            'subtopic_id': 'st-$topicId-2',
            'topic_id': topicId,
            'subtopic_label': 'Problem Solving',
            'title': '$topicName - Daily Practice Problems',
            'file_url': samplePdfUrl,
            'file_size_kb': 410,
            'position': 2,
          });
        }
      }
    }

    return {
      'course_subjects': subjects,
      'course_topics': topics,
      'course_subtopics': subtopics,
      'subtopic_videos': videos,
      'subtopic_pdfs': pdfs,
    };
  }

  /// Chapters + lessons used by the legacy Course Player screen.
  static Map<String, List<Map<String, dynamic>>> _coursePlayerContent() {
    final chapters = <Map<String, dynamic>>[];
    final lessons = <Map<String, dynamic>>[];
    const titles = {
      1: ['Introduction to Vectors', 'Motion in One Dimension', 'Projectile Motion'],
      2: ['Newton\'s Laws', 'Friction', 'Circular Motion'],
    };
    for (final courseId in ['c-jee', 'c-jee-crash']) {
      for (final entry in titles.entries) {
        final chapterId = 'ch-$courseId-${entry.key}';
        chapters.add({
          'id': chapterId,
          'course_id': courseId,
          'title': entry.key == 1 ? 'Kinematics' : 'Laws of Motion',
          'position': entry.key,
        });
        for (var i = 0; i < entry.value.length; i++) {
          lessons.add({
            'id': 'lesson-$courseId-${entry.key}-${i + 1}',
            'course_id': courseId,
            'chapter_id': chapterId,
            'title': entry.value[i],
            'position': i + 1,
            'duration_seconds': 1800 + i * 300,
            'video_url': sampleVideoUrl,
            'is_free_preview': i == 0,
            'type': 'video',
          });
        }
      }
    }
    return {'chapters': chapters, 'lessons': lessons};
  }

  // ── Live classes ─────────────────────────────────────────────────────────

  static List<Map<String, dynamic>> _liveClasses(String Function(Duration) at) {
    Map<String, dynamic> live(
      String id,
      String title,
      String subject,
      String educator,
      Duration startsIn,
      Duration length,
      String status, {
      String? courseId,
    }) => {
      'id': id,
      'slug': id,
      'title': title,
      'subject': subject,
      'educator_name': educator,
      'educator_avatar': null,
      'starts_at': at(startsIn),
      'ends_at': at(startsIn + length),
      // No meeting link in development mode: the room shows its
      // "link not available" state instead of opening an external meeting.
      'meeting_url': null,
      'status': status,
      'description': 'Live interactive session on $title.',
      'recording_url': null,
      'course_id': courseId,
    };

    const hour = Duration(hours: 1);
    return [
      live('live-now', 'Rotational Motion', 'Physics',
          'Dr. Anil Mehta', const Duration(minutes: -20), hour, 'live',
          courseId: 'c-jee'),
      live('live-up-1', 'Organic Chemistry: Reaction Mechanisms', 'Chemistry',
          'Prof. Neha Verma', const Duration(hours: 3), hour, 'scheduled',
          courseId: 'c-jee'),
      live('live-up-2', 'Definite Integration - Important PYQs', 'Mathematics',
          'Mr. Rohit Jain', const Duration(days: 1, hours: 2), hour,
          'scheduled', courseId: 'c-jee'),
      live('live-up-3', 'Human Physiology - Rapid Revision', 'Biology',
          'Dr. Kavita Rao', const Duration(days: 2, hours: 1), hour,
          'scheduled', courseId: 'c-neet-bio'),
      live('live-done-1', 'Laws of Motion - Concept Builder', 'Physics',
          'Dr. Anil Mehta', const Duration(days: -1, hours: -2), hour,
          'completed', courseId: 'c-jee'),
      live('live-done-2', 'Chemical Bonding - Doubt Session', 'Chemistry',
          'Prof. Neha Verma', const Duration(days: -3), hour, 'completed',
          courseId: 'c-jee'),
      live('live-cancelled', 'Cancelled Session', 'Physics', 'Dr. Anil Mehta',
          const Duration(days: 1), hour, 'cancelled'),
    ];
  }

  // ── Tests ────────────────────────────────────────────────────────────────

  static List<Map<String, dynamic>> _tests(String Function(Duration) at) {
    Map<String, dynamic> test({
      required String id,
      required String title,
      required String type,
      required String pattern,
      required List<String> subjects,
      required int minutes,
      required int questions,
      required num totalMarks,
      String? courseId,
      String description = '',
    }) => {
      'id': id,
      'slug': id,
      'title': title,
      'description': description.isEmpty
          ? 'Attempt all questions. +4 for a correct answer, -1 for a wrong '
                'MCQ answer, 0 for unattempted.'
          : description,
      'test_type': type,
      'exam_pattern': pattern,
      'subjects': subjects,
      'duration_minutes': minutes,
      'total_marks': totalMarks,
      'total_questions': questions,
      'correct_marks': 4,
      'wrong_marks': -1,
      'visibility': 'public',
      'starts_at': null,
      'ends_at': null,
      'course_id': courseId,
      'cbt_allowed_batch_ids': <String>[],
      'test_mode': 'digital',
      'results_released_at': at(const Duration(days: -1)),
      'is_published': true,
      'created_at': at(const Duration(days: -10)),
    };

    return [
      test(
        id: 't-jee-full-1',
        title: 'JEE Main Full Syllabus Mock Test 1',
        type: 'full_syllabus',
        pattern: 'JEE Main',
        subjects: const ['Physics', 'Chemistry', 'Mathematics'],
        minutes: 60,
        questions: 12,
        totalMarks: 48,
      ),
      test(
        id: 't-kinematics',
        title: 'Kinematics - Part Test',
        type: 'part_test',
        pattern: 'JEE Main',
        subjects: const ['Physics'],
        minutes: 30,
        questions: 4,
        totalMarks: 16,
        courseId: 'c-jee',
      ),
      test(
        id: 't-calculus-practice',
        title: 'Calculus Daily Practice',
        type: 'practice',
        pattern: 'JEE Main',
        subjects: const ['Mathematics'],
        minutes: 20,
        questions: 4,
        totalMarks: 16,
        courseId: 'c-jee',
      ),
      test(
        id: 't-chem-weekly',
        title: 'Chemistry Weekly Review Test',
        type: 'review_test',
        pattern: 'JEE Main',
        subjects: const ['Chemistry'],
        minutes: 30,
        questions: 4,
        totalMarks: 16,
      ),
      test(
        id: 't-neet-bio',
        title: 'NEET Biology Practice Test',
        type: 'practice',
        pattern: 'NEET',
        subjects: const ['Biology'],
        minutes: 20,
        questions: 4,
        totalMarks: 16,
      ),
    ];
  }

  static List<Map<String, dynamic>> _testQuestions() {
    final rows = <Map<String, dynamic>>[];
    void add(String testId, List<_Q> qs, {int startPosition = 1}) {
      for (var i = 0; i < qs.length; i++) {
        rows.add(qs[i].toRow(testId, startPosition + i));
      }
    }

    add('t-kinematics', _physics);
    add('t-chem-weekly', _chemistry);
    add('t-calculus-practice', _maths);
    add('t-neet-bio', _biology);
    add('t-jee-full-1', [
      for (final q in [..._physics, ..._chemistry, ..._maths])
        q.copyWithId('full-${q.id}'),
    ]);
    return rows;
  }

  static const _physics = [
    _Q(
      'q-kin-1',
      'Physics',
      'A car accelerates uniformly from rest to 20 m/s in 5 s. What is its acceleration?',
      ['2 m/s²', '4 m/s²', '5 m/s²', '10 m/s²'],
      1,
      'a = (v − u) / t = (20 − 0) / 5 = 4 m/s².',
    ),
    _Q(
      'q-kin-2',
      'Physics',
      'The slope of a velocity–time graph gives the:',
      ['Displacement', 'Speed', 'Acceleration', 'Distance'],
      2,
      'Slope of v–t graph = dv/dt = acceleration.',
    ),
    _Q(
      'q-kin-3',
      'Physics',
      'A ball is thrown vertically upward. At the highest point, its:',
      [
        'Velocity is zero and acceleration is g downward',
        'Velocity and acceleration are both zero',
        'Velocity is maximum',
        'Acceleration is zero',
      ],
      0,
      'At the top v = 0, but gravity still acts, so a = g downward.',
    ),
    _Q(
      'q-kin-4',
      'Physics',
      'A body falls freely from rest for 2 s (g = 10 m/s²). Find the distance fallen in metres.',
      [],
      '20',
      's = ½gt² = ½ × 10 × 4 = 20 m.',
      type: 'integer',
    ),
  ];

  static const _chemistry = [
    _Q(
      'q-chem-1',
      'Chemistry',
      'How many moles are present in 36 g of water (H₂O)?',
      ['1', '1.5', '2', '3'],
      2,
      'Molar mass of H₂O = 18 g/mol, so 36 / 18 = 2 mol.',
    ),
    _Q(
      'q-chem-2',
      'Chemistry',
      'The number of electrons in the M shell of a neutral argon atom (Z = 18) is:',
      ['2', '8', '10', '18'],
      1,
      'Configuration 2, 8, 8 → the M shell holds 8 electrons.',
    ),
    _Q(
      'q-chem-3',
      'Chemistry',
      'Which molecule has a linear shape?',
      ['H₂O', 'NH₃', 'CO₂', 'CH₄'],
      2,
      'CO₂ is sp hybridised with a bond angle of 180°.',
    ),
    _Q(
      'q-chem-4',
      'Chemistry',
      'Avogadro\'s number is approximately:',
      ['6.022 × 10²²', '3.011 × 10²³', '6.022 × 10²⁴', '6.022 × 10²³'],
      3,
      'Nₐ ≈ 6.022 × 10²³ per mole.',
    ),
  ];

  static const _maths = [
    _Q(
      'q-math-1',
      'Mathematics',
      'What is the derivative of x³ with respect to x?',
      ['x²', '3x²', '3x³', 'x⁴/4'],
      1,
      'd/dx (xⁿ) = n·xⁿ⁻¹ → 3x².',
    ),
    _Q(
      'q-math-2',
      'Mathematics',
      'The value of lim (x→0) sin x / x is:',
      ['0', '1', '∞', 'Does not exist'],
      1,
      'A standard limit: sin x / x → 1 as x → 0.',
    ),
    _Q(
      'q-math-3',
      'Mathematics',
      'If f(x) = 2x + 3, then f(f(1)) equals:',
      ['10', '11', '13', '15'],
      2,
      'f(1) = 5 and f(5) = 13.',
    ),
    _Q(
      'q-math-4',
      'Mathematics',
      'Find the slope of the tangent to y = x² at x = 3.',
      [],
      '6',
      'dy/dx = 2x = 6 at x = 3.',
      type: 'integer',
    ),
  ];

  static const _biology = [
    _Q(
      'q-bio-1',
      'Biology',
      'Which organelle is known as the powerhouse of the cell?',
      ['Ribosome', 'Mitochondrion', 'Golgi apparatus', 'Lysosome'],
      1,
      'Mitochondria produce ATP through cellular respiration.',
    ),
    _Q(
      'q-bio-2',
      'Biology',
      'The functional unit of the kidney is the:',
      ['Neuron', 'Alveolus', 'Nephron', 'Villus'],
      2,
      'Each kidney contains about a million nephrons.',
    ),
    _Q(
      'q-bio-3',
      'Biology',
      'Which plant group has vascular tissue but no seeds?',
      ['Bryophytes', 'Pteridophytes', 'Gymnosperms', 'Angiosperms'],
      1,
      'Pteridophytes (ferns) are vascular but reproduce by spores.',
    ),
    _Q(
      'q-bio-4',
      'Biology',
      'The normal human blood pressure is about:',
      ['80/120 mm Hg', '120/80 mm Hg', '140/100 mm Hg', '100/60 mm Hg'],
      1,
      'Systolic/diastolic ≈ 120/80 mm Hg.',
    ),
  ];

  // ── Misc ─────────────────────────────────────────────────────────────────

  static List<Map<String, dynamic>> _notifications(
    String Function(Duration) at,
  ) {
    Map<String, dynamic> n(
      String id,
      String title,
      String body,
      String type,
      Duration ago, {
      bool read = false,
      String? link,
    }) => {
      'id': id,
      'user_id': uid,
      'title': title,
      'body': body,
      'type': type,
      'link': link,
      'read_at': read ? at(ago + const Duration(minutes: 5)) : null,
      'archived_at': null,
      'created_at': at(ago),
    };

    return [
      n('n-1', 'Live class starting now',
          'Rotational Motion has started. Join now!',
          'live_class', const Duration(minutes: -20), link: '/live/live-now'),
      n('n-2', 'New test available',
          'JEE Main Full Syllabus Mock Test 1 is now open for you.', 'test',
          const Duration(hours: -5), link: '/test-instructions/t-jee-full-1'),
      n('n-3', 'Result released',
          'Your Kinematics - Part Test result is out. Check your rank!', 'test',
          const Duration(days: -4), read: true,
          link: '/test-result/att-kinematics'),
      n('n-4', 'New lectures added',
          '6 new lectures were added to JEE Main & Advanced 2027.', 'course',
          const Duration(days: -1), link: '/my-courses/c-jee'),
      n('n-5', 'Welcome to Vidhigya!',
          'Explore your courses, attend live classes and track your progress.',
          'system', const Duration(days: -7), read: true),
      n('n-6', 'Upcoming class tomorrow',
          'Definite Integration - Important PYQs is scheduled for tomorrow.',
          'live_class', const Duration(hours: -2)),
    ];
  }

  static List<Map<String, dynamic>> _books() => [
    _product('book-phy', 'Physics Concept Builder (JEE)', 'Vidhigya Faculty',
        'IIT-JEE', 'Class 11-12', 899, 1199, 1),
    _product('book-chem', 'Organic Chemistry Simplified', 'Vidhigya Faculty',
        'IIT-JEE', 'Class 11-12', 749, 999, 2),
    _product('book-bio', 'NCERT Biology at a Glance', 'Vidhigya Medical Team',
        'NEET', 'Class 11-12', 699, 899, 3),
    _product('book-math', 'Mathematics PYQ Workbook', 'Vidhigya Faculty',
        'IIT-JEE', 'Class 12', 649, 849, 4),
  ];

  static List<Map<String, dynamic>> _modulePacks() => [
    _product('pack-jee', 'JEE Complete Module Pack', null, 'IIT-JEE',
        'Class 11-12', 4999, 6499, 1),
    _product('pack-neet', 'NEET Complete Module Pack', null, 'NEET',
        'Class 11-12', 4599, 5999, 2),
    _product('pack-found', 'Foundation Module Pack', null, 'Pre Foundation',
        'Class 9-10', 2999, 3999, 3),
  ];

  static Map<String, dynamic> _product(
    String id,
    String title,
    String? author,
    String exam,
    String classLevel,
    num price,
    num originalPrice,
    int sort,
  ) => {
    'id': id,
    'slug': id,
    'title': title,
    'author': author,
    'cover_url': null,
    'target_exam': exam,
    'class_level': classLevel,
    'price': price,
    'original_price': originalPrice,
    'is_published': true,
    'sort_order': sort,
    'created_at': DateTime.now().toUtc().toIso8601String(),
  };

  static Map<String, dynamic> _centre(String id, String city, String area) => {
    'id': id,
    'city': city,
    'area': area,
    'is_published': true,
    'is_suspended': false,
  };

  static Map<String, dynamic> _enrollment(
    String id,
    String courseId,
    int progress,
    String lastAccessed,
    String created,
  ) => {
    'id': id,
    'user_id': uid,
    'course_id': courseId,
    'progress_percent': progress,
    'last_accessed_at': lastAccessed,
    'is_active': true,
    'created_at': created,
    'expires_at': null,
  };

  static Map<String, dynamic> _review(
    String id,
    String courseId,
    int rating,
    String text,
    String created,
  ) => {
    'id': id,
    'course_id': courseId,
    'user_id': 'reviewer-$id',
    'rating': rating,
    'review': text,
    'created_at': created,
  };

  static const _privacyHtml = '''
<h2>Privacy Policy</h2>
<p><em>Sample content shown in development mode.</em></p>
<p>Vidhigya respects your privacy. This policy explains what information the
Vidhigya app collects, how it is used and the choices you have.</p>
<h3>Information we collect</h3>
<ul>
<li>Account details such as your name, mobile number, class and target exam.</li>
<li>Learning activity such as lectures watched, tests attempted and scores.</li>
</ul>
<h3>How we use it</h3>
<p>To provide courses, live classes and tests, personalise your learning and
send important updates about your account.</p>
<h3>Contact</h3>
<p>For privacy questions, contact the Vidhigya support team.</p>
''';

  static const _termsHtml = '''
<h2>Terms of Service</h2>
<p><em>Sample content shown in development mode.</em></p>
<p>By using the Vidhigya app you agree to these terms.</p>
<h3>Use of the service</h3>
<ul>
<li>Your account is personal and must not be shared.</li>
<li>Course content is for your personal learning only and may not be
redistributed.</li>
</ul>
<h3>Payments and refunds</h3>
<p>Course fees, validity and refund rules are shown on each course page.</p>
<h3>Contact</h3>
<p>For any questions about these terms, contact the Vidhigya support team.</p>
''';
}

/// Compact question definition for the seed bank.
class _Q {
  const _Q(
    this.id,
    this.subject,
    this.text,
    this.options,
    this.correct,
    this.explanation, {
    this.type = 'mcq',
  });

  final String id;
  final String subject;
  final String text;
  final List<String> options;

  /// Option index (int) for MCQs, or the exact answer string for integer type.
  final Object correct;
  final String explanation;
  final String type;

  _Q copyWithId(String newId) =>
      _Q(newId, subject, text, options, correct, explanation, type: type);

  Map<String, dynamic> toRow(String testId, int position) => {
    'id': id,
    'test_id': testId,
    'position': position,
    'question_text': text,
    'question_image_url': null,
    'options': options,
    'option_images': null,
    'subject': subject,
    'question_type': type,
    'marks_correct': 4,
    'marks_wrong': type == 'integer' ? 0 : -1,
    'is_bonus': false,
    'correct_answer': correct,
    'numerical_answer': type == 'integer' ? correct : null,
    'explanation': explanation,
  };
}
