/**
 * محددات CSS مركزية لتطبيق أشيائي
 * Ashyaai — Centralized Selectors
 *
 * الفائدة: إذا تغيّرت أسماء الكلاسات في Flutter،
 * نعدّل هنا فقط بدلاً من كل ملفات الاختبارات.
 */

export const SELECTORS = {
  // ======== شريط التنقل السفلي ========
  bottomNav: '.bot-nav',
  bottomNavItems: '.bot-nav .ni',
  bottomNavActive: '.bot-nav .ni.active',
  bottomNavLabel: (index: number) => `.bot-nav .ni:nth-child(${index + 1})`,

  // ======== زر الكاميرا البرتقالي (داخل شريط البحث) ========
  cameraBtn: '.cam-btn',

  // ======== زر الفلتر/الخيارات (أيقونة التروس) ========
  filterBtn: '#filterBtn',

  // ======== شريط البحث ========
  searchBox: '.search-box',
  searchInput: '#searchInput',

  // ======== الفئات ========
  categories: '#categories',
  categoryBtn: '.cat',
  categoryActive: '.cat.active',

  // ======== بطاقات الإعلانات ========
  grid: '#grid',
  card: '.card',
  cardTitle: '.card-title',
  cardPrice: '.card-price',
  cardFav: '.card-fav',

  // ======== النموذج (Modal) ========
  modal: '#modal',
  modalOverlay: '.modal-overlay',
  modalOpen: '.modal-overlay.open',
  modalTitle: '.modal-title',
  uploadArea: '#uploadArea',
  submitBtn: '#submitAdBtn',

  // ======== FAB (زر الإضافة العائم) ========
  fab: '#fabBtn',
  fabWrap: '.fab-wrap',

  // ======== شريط العنوان (Header) ========
  header: '.header',
  headerTitle: '.header-title',
  themeToggle: '#themeToggle',
} as const;