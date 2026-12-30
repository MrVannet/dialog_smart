import 'package:flutter/widgets.dart';

import 'app_state.dart';

const Map<String, String> _km = {
  'Dialog Smart': 'Dialog Smart',
  'Dialog gallery': 'វិចិត្រសាល Dialog',
  'Bottom sheet gallery': 'វិចិត្រសាល Bottom sheet',
  'Components': 'សមាសភាគ',
  'Product catalog': 'កាតាឡុកផលិតផល',
  'Shopping cart': 'កន្ត្រកទំនិញ',
  'Checkout': 'ការបញ្ជាទិញ',
  'Payment demo': 'ការសាកល្បងទូទាត់',
  'Order tracking': 'តាមដានការបញ្ជាទិញ',
  'Wishlist': 'បញ្ជីចង់បាន',
  'Theme playground': 'សាកល្បងរចនាបថ',
  'Animation playground': 'សាកល្បងចលនា',
  'Dynamic data': 'ទិន្នន័យឌីណាមិក',
  'Settings': 'ការកំណត់',
  'Shop': 'ហាង',
  'Explore': 'ស្វែងយល់',
  'Playgrounds': 'កន្លែងសាកល្បង',
  'Style': 'រចនាបថ',
  'Light': 'ភ្លឺ',
  'Dark': 'ងងឹត',
  'Appearance': 'រូបរាង',
  'Language': 'ភាសា',
  'Animation': 'ចលនា',
  'Shop popups': 'ផ្ទាំងរបស់ហាង',
  'Window': 'ទំហំផ្ទាំង',
  'Full': 'ពេញ',
  'Mobile': 'ទូរសព្ទ',
  'Tablet': 'ថេប្លេត',
  'Desktop': 'កុំព្យូទ័រ',
  'Your cart is empty': 'កន្ត្រករបស់អ្នកទទេ',
  'Your wishlist is empty': 'បញ្ជីចង់បានទទេ',
  'Browse products': 'មើលផលិតផល',
  'Choose options': 'ជ្រើសរើសជម្រើស',
  'Reviews': 'ការវាយតម្លៃ',
  'Write a review': 'សរសេរការវាយតម្លៃ',
  'Search products': 'ស្វែងរកផលិតផល',
  'Sort': 'តម្រៀប',
  'Filter': 'តម្រង',
  'Open': 'បើក',
  'Preview': 'មើលជាមុន',
  'Source code': 'កូដប្រភព',
  'Customize': 'កែសម្រួល',
  'Copy': 'ចម្លង',
  'Copied': 'បានចម្លង',
  'Cancel order': 'បោះបង់ការបញ្ជាទិញ',
  'Fictional products. Payments are mocked.':
      'ផលិតផលប្រឌិត។ ការទូទាត់គ្រាន់តែជាការសាកល្បង។',
  'Modern, adaptive and data-driven dialog experiences for Flutter.':
      'បទពិសោធន៍ dialog ទំនើប បត់បែន និងផ្អែកលើទិន្នន័យ សម្រាប់ Flutter។',
};

extension Translate on BuildContext {
  /// [text] in the language of the app. Falls back to English.
  String tr(String text) =>
      app.locale.languageCode == 'km' ? _km[text] ?? text : text;
}
