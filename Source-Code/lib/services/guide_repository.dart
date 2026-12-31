import '../models/checklist_item.dart';
import '../models/guide_content.dart';

abstract final class GuideRepository {
  static const List<GuideArticle> articles = [
    GuideArticle(
      id: 'catchment',
      category: 'Setup',
      title: 'Prepare Your Roof Catchment',
      summary: 'A clean, properly sloped roof maximizes both yield and water clarity.',
      steps: [
        'Inspect roof surfaces for peeling paint, moss, or rust before the rainy season.',
        'Install stainless-steel gutter guards to keep leaves and twigs out of downpipes.',
        'Confirm gutters slope at least 1:100 toward the downpipe to avoid stagnant pooling.',
      ],
    ),
    GuideArticle(
      id: 'first_flush',
      category: 'Filtration',
      title: 'Install a First-Flush Diverter',
      summary: 'Diverting the initial dusty runoff keeps tanks significantly cleaner.',
      steps: [
        'Size the diverter at roughly 10–20 L per 10 m² of roof area in dusty regions.',
        'Include a slow-release trickle valve so the chamber resets between storms.',
        'Add a leaf screen upstream of the diverter to prevent clogging.',
      ],
    ),
    GuideArticle(
      id: 'storage',
      category: 'Storage',
      title: 'Protect Your Storage Tank',
      summary: 'Opaque, sealed tanks prevent algae growth and mosquito breeding.',
      steps: [
        'Place the tank on a level, reinforced pad rated for full water weight (1,000 L = 1 ton).',
        'Fit fine insect mesh over both the inlet and overflow pipe openings.',
        'Direct the overflow away from building foundations or into a recharge pit.',
      ],
    ),
    GuideArticle(
      id: 'seasonal',
      category: 'Maintenance',
      title: 'Seasonal Maintenance Routine',
      summary: 'Quick quarterly checks keep harvesting efficiency high all year.',
      steps: [
        'Clean gutters and inlet screens at the start of every wet season.',
        'Inspect tank seals, valves, and taps for drips or UV wear twice a year.',
        'Drain and rinse sediment from the tank bottom every 2–3 years.',
      ],
    ),
  ];

  static const List<ChecklistItem> defaultChecklist = [
    ChecklistItem(
      id: 'chk_gutters',
      category: 'Pre-Monsoon',
      title: 'Clear roof & gutters of debris',
      description: 'Remove dry leaves, twigs, and bird droppings from catchment surfaces.',
    ),
    ChecklistItem(
      id: 'chk_guards',
      category: 'Pre-Monsoon',
      title: 'Check leaf mesh & downpipe screens',
      description: 'Repair any tears so organic matter cannot enter the tank.',
    ),
    ChecklistItem(
      id: 'chk_flush',
      category: 'Filtration',
      title: 'Test first-flush diverter valve',
      description: 'Confirm the chamber drains slowly and seals properly when full.',
    ),
    ChecklistItem(
      id: 'chk_mesh',
      category: 'Storage',
      title: 'Inspect mosquito-proof overflow screen',
      description: 'Ensure all tank openings remain tightly sealed against insects.',
    ),
    ChecklistItem(
      id: 'chk_base',
      category: 'Storage',
      title: 'Verify tank base & plumbing leaks',
      description: 'Look for damp spots, settling cracks, or dripping outlet taps.',
    ),
    ChecklistItem(
      id: 'chk_recharge',
      category: 'Overflow',
      title: 'Confirm overflow drainage path',
      description: 'Make sure excess water flows safely away from foundations.',
    ),
  ];

  static const List<FaqItem> faqs = [
    FaqItem(
      question: 'How is rainwater harvest volume calculated?',
      answer: 'Harvested liters = Roof area (m²) × Rainfall (mm) × Runoff coefficient × First-flush factor. One millimeter of rain falling on one square meter equals exactly one liter.',
    ),
    FaqItem(
      question: 'Why does roof material change the result?',
      answer: 'Smooth metal sheets shed about 90% of rainfall, whereas rougher concrete or green roofs absorb or retain more water before it reaches the gutter.',
    ),
    FaqItem(
      question: 'Is harvested rainwater safe to drink?',
      answer: 'Untreated roof runoff is best for gardening, laundry, and flushing. Drinking use requires multi-stage filtration, disinfection (UV/chlorination), and periodic water testing.',
    ),
    FaqItem(
      question: 'How big should my storage tank be?',
      answer: 'A practical tank covers your daily non-potable demand during a typical dry spell without oversizing beyond what annual rainfall can realistically refill.',
    ),
    FaqItem(
      question: 'Does this app work completely offline?',
      answer: 'Yes. All formulas, guide articles, checklists, preferences, and saved calculations are stored locally on your device using SharedPreferences.',
    ),
  ];
}
