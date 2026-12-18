import 'package:cloud_firestore/cloud_firestore.dart';

class DataSeeder {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> seedInitialData() async {
    print("🌱 Starting Database Seeding with Correct University Data...");

    // 1. قائمة التصنيفات (Categories)
    // هذه القائمة عامة ولا تتبع لكلية معينة (أنواع المواد المعروضة)
    final List<Map<String, dynamic>> categories = [
      {'id': 'cat_books', 'name': 'Books (كتب جامعية)'},
      {'id': 'cat_summaries', 'name': 'Summaries & Notes (ملخصات ودوسيات)'},
      {'id': 'cat_past_exams', 'name': 'Past Exams (أسئلة سنوات)'},
      {'id': 'cat_tools', 'name': 'Tools & Stationery (أدوات وقرطاسية)'},
      {'id': 'cat_electronics', 'name': 'Electronics (حاسبات وأجهزة)'},
      {'id': 'cat_other', 'name': 'Other (أخرى)'},
    ];

    await _db.collection('metadata').doc('categories_list').set({
      'list': categories,
    });
    print("✅ Categories Seeded.");

    // 2. قائمة الكليات والتخصصات (Faculties & Majors)
    // تم نسخ البيانات بدقة حسب رسالتك
    final List<Map<String, dynamic>> faculties = [
      {
        'id': 'fac_sharia',
        'name': 'Faculty of Sharia',
        'majors': [
          {'id': 'fiqh', 'name': 'Fiqh and Usul al-Fiqh'},
          {'id': 'usul_din', 'name': 'Usul al-Din'},
        ],
      },
      {
        'id': 'fac_arts',
        'name': 'Faculty of Arts',
        'majors': [
          {'id': 'ar_lit', 'name': 'Arabic Language and Literature'},
          {'id': 'en_lit', 'name': 'English Language and Literature'},
          {'id': 'trans', 'name': 'Translation'},
          {'id': 'app_eng', 'name': 'Applied English Language'},
          {'id': 'hist', 'name': 'History'},
        ],
      },
      {
        'id': 'fac_sci',
        'name': 'Faculty of Science',
        'majors': [
          {'id': 'math', 'name': 'Mathematics'},
          {'id': 'phys', 'name': 'Physics'},
        ],
      },
      {
        'id': 'fac_it',
        'name': 'Faculty of Information Technology',
        'majors': [
          {'id': 'se', 'name': 'Software Engineering'},
          {'id': 'cs', 'name': 'Computer Science'},
          {'id': 'ai', 'name': 'Artificial Intelligence'},
          {'id': 'cyb', 'name': 'Cybersecurity'},
        ],
      },
      {
        'id': 'fac_eco',
        'name': 'Faculty of Economics and Administrative Sciences',
        'majors': [
          {'id': 'bit', 'name': 'Business Information Technology'},
          {'id': 'acc', 'name': 'Accounting'},
          {'id': 'ba', 'name': 'Business Administration'},
          {'id': 'fin_tech', 'name': 'Financial Technology'},
          {'id': 'dig_mkt', 'name': 'Digital Marketing and Social Media'},
          {'id': 'eco', 'name': 'Economics'},
          {'id': 'ais', 'name': 'Accounting Information Systems'},
          {'id': 'isl_bank', 'name': 'Islamic Banking'},
        ],
      },
      {
        'id': 'fac_edu',
        'name': 'Faculty of Educational Sciences',
        'majors': [
          {'id': 'class_teacher', 'name': 'Classroom Teacher'},
          {'id': 'early_child', 'name': 'Early Childhood Education'},
          {'id': 'phys_edu', 'name': 'Physical Education'},
        ],
      },
      {
        'id': 'fac_law',
        'name': 'Faculty of Law',
        'majors': [
          {'id': 'law', 'name': 'Law'},
        ],
      },
      {
        'id': 'fac_med_sci',
        'name': 'Faculty of Allied Medical Sciences',
        'majors': [
          {'id': 'med_lab', 'name': 'Medical Laboratory Sciences'},
          {'id': 'aud_speech', 'name': 'Applied Audiology and Speech Therapy'},
          {
            'id': 'clin_nut',
            'name': 'Clinical Nutrition and Dietetics Technology',
          },
          {'id': 'med_img', 'name': 'Medical Imaging Technologies'},
          {'id': 'phys_ther', 'name': 'Physical Therapy'},
        ],
      },
      {
        'id': 'fac_nurs',
        'name': 'Faculty of Nursing',
        'majors': [
          {'id': 'nurs', 'name': 'Nursing'},
        ],
      },
      {
        'id': 'fac_eng_tech',
        'name': 'Faculty of Technological Engineering',
        'majors': [
          {'id': 'civ_eng', 'name': 'Civil Engineering'},
          {'id': 'arch_eng', 'name': 'Architectural Engineering'},
          {'id': 'elec_eng', 'name': 'Electrical Engineering'},
          {'id': 'mech_eng', 'name': 'Mechanical Engineering'},
          {'id': 'energy_eng', 'name': 'Energy Engineering'},
        ],
      },
      {
        'id': 'fac_pharm',
        'name': 'Faculty of Pharmacy',
        'majors': [
          {'id': 'pharm', 'name': 'Pharmacy'},
        ],
      },
      {
        'id': 'fac_art_des',
        'name': 'Faculty of Arts and Design',
        'majors': [
          {'id': 'graph_des', 'name': 'Graphic Design'},
          {'id': 'int_des', 'name': 'Interior Design'},
        ],
      },
      {
        'id': 'fac_media',
        'name': 'Faculty of Media',
        'majors': [
          {'id': 'journ', 'name': 'Journalism and Digital Media'},
          {'id': 'radio_tv', 'name': 'Radio and Television'},
          {'id': 'pr_ads', 'name': 'Public Relations and Advertising'},
        ],
      },
      {
        'id': 'fac_dent',
        'name': 'Faculty of Dentistry',
        'majors': [
          {'id': 'dds', 'name': 'Doctor of Dental Surgery'},
        ],
      },
      {
        'id': 'tech_col', // تم اعتبارها كلية كما طلبت
        'name': 'Technical Intermediate College',
        'majors': [
          {
            'id': 'hybrid_veh',
            'name': 'Electric and Hybrid Vehicle Maintenance',
          },
          {'id': 'anim_arts', 'name': 'Animation Arts'},
          {'id': 'renew_eng', 'name': 'Renewable Energy Technology'},
          {
            'id': 'ai_robot',
            'name': 'Artificial Intelligence and Robotics Engineering',
          },
          {
            'id': 'arch_int_tech',
            'name': 'Architectural Engineering and Interior Design',
          },
          {'id': 'cyb_tech', 'name': 'Cybersecurity'},
          {'id': 'dig_med_tech', 'name': 'Digital Media'},
          {'id': 'app_eng_tech', 'name': 'Applied English Language'},
          {'id': 'tech_acc', 'name': 'Technical Accounting'},
          {'id': 'e_bus', 'name': 'Electronic Business Management'},
        ],
      },
    ];

    await _db.collection('metadata').doc('faculties_list').set({
      'list': faculties,
    });

    print("✅ Faculties & Majors Seeded Successfully!");
    print("🎉 Database is ready for the app.");
  }
}
