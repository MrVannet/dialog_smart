import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../core/enums/smart_enums.dart';

/// Every text that the components show or read out by themselves.
///
/// The base class is English. Extend it to translate or reword texts, and pass
/// your class to [SmartDialogLocalizationsDelegate]:
///
/// ```dart
/// class ShopTexts extends SmartDialogLocalizations {
///   const ShopTexts();
///   @override
///   String get addToCart => 'Put in basket';
/// }
/// ```
// The getters are named after their English text, so documenting each one
// would only repeat it.
// ignore_for_file: public_member_api_docs
class SmartDialogLocalizations {
  /// English.
  const SmartDialogLocalizations();

  /// Texts for [context].
  ///
  /// Works without a delegate: Khmer for the `km` locale, English otherwise.
  static SmartDialogLocalizations of(BuildContext context) =>
      Localizations.of<SmartDialogLocalizations>(
        context,
        SmartDialogLocalizations,
      ) ??
      _builtIn(Localizations.maybeLocaleOf(context));

  /// General title of a message with this [tone].
  String ofTone(SmartTone tone) => switch (tone) {
    SmartTone.neutral || SmartTone.info => info,
    SmartTone.success => success,
    SmartTone.warning => warning,
    SmartTone.error => error,
  };

  static SmartDialogLocalizations _builtIn(Locale? locale) =>
      locale?.languageCode == 'km'
      ? const SmartDialogLocalizationsKm()
      : const SmartDialogLocalizations();

  /// Delegate with the built-in English and Khmer texts.
  static const LocalizationsDelegate<SmartDialogLocalizations> delegate =
      SmartDialogLocalizationsDelegate();

  // General actions.
  String get ok => 'OK';
  String get cancel => 'Cancel';
  String get confirm => 'Confirm';
  String get close => 'Close';
  String get done => 'Done';
  String get apply => 'Apply';
  String get reset => 'Reset';
  String get retry => 'Try again';
  String get submit => 'Submit';
  String get remove => 'Remove';
  String get allow => 'Allow';
  String get notNow => 'Not now';
  String get dismiss => 'Dismiss';
  String get selected => 'Selected';

  // States.
  String get loading => 'Loading';
  String get success => 'Success';
  String get error => 'Something went wrong';
  String get warning => 'Warning';
  String get info => 'Information';
  String get emptyTitle => 'Nothing here yet';
  String get noResults => 'No results found';
  String get loadMoreFailed => 'Could not load more';

  // Sheets and selection.
  String get dragHandle => 'Drag handle';
  String get expand => 'Expand';
  String get collapse => 'Collapse';
  String get search => 'Search';
  String get clearSearch => 'Clear search';
  String get filters => 'Filters';
  String get sortBy => 'Sort by';
  String get priceRange => 'Price range';
  String selectedCount(int count) => '$count selected';

  // Product.
  String get addToCart => 'Add to cart';
  String get addedToCart => 'Added to cart';
  String get viewCart => 'View cart';
  String get continueShopping => 'Continue shopping';
  String get viewDetails => 'View details';
  String get selectOptions => 'Select options';
  String get quantity => 'Quantity';
  String get decreaseQuantity => 'Decrease quantity';
  String get increaseQuantity => 'Increase quantity';
  String get addToWishlist => 'Add to wishlist';
  String get removeFromWishlist => 'Remove from wishlist';
  String get addedToWishlist => 'Saved to your wishlist';
  String get removedFromWishlist => 'Removed from your wishlist';
  String get unavailableCombination => 'This combination is not available';
  String get inStock => 'In stock';
  String get outOfStock => 'Out of stock';
  String get preorder => 'Pre-order';
  String get notifyMe => 'Notify me';
  String get flashSale => 'Flash sale';
  String get saleEnded => 'This sale has ended';
  String get endsIn => 'Ends in';
  String get shopNow => 'Shop now';
  String get priceChanged => 'Price changed';
  String get previousPrice => 'Previous price';
  String get newPrice => 'New price';
  String get acceptPrice => 'Accept new price';
  String get originalPrice => 'Original price';
  String get discount => 'Discount';
  String lowStock(int count) => 'Only $count left';
  String percentOff(String percent) => '$percent off';
  String imageOf(int index, int count) => 'Image $index of $count';
  String stockMessage(String product, String status) => '$product: $status';

  // Cart and checkout.
  String get cart => 'Cart';
  String get cartEmpty => 'Your cart is empty';
  String get removeItemTitle => 'Remove this item?';
  String get moveToWishlist => 'Move to wishlist';
  String get coupon => 'Coupon';
  String get coupons => 'Coupons';
  String get couponCode => 'Coupon code';
  String get checkout => 'Checkout';
  String get subtotal => 'Subtotal';
  String get shipping => 'Shipping';
  String get tax => 'Tax';
  String get total => 'Total';
  String get free => 'Free';
  String get orderSummary => 'Order summary';
  String get placeOrder => 'Place order';
  String get paymentMethod => 'Payment method';
  String get shippingMethod => 'Shipping method';
  String get shippingAddress => 'Shipping address';
  String get addAddress => 'Add an address';
  String get defaultLabel => 'Default';
  String get edit => 'Edit';
  String itemCount(int count) => count == 1 ? '1 item' : '$count items';

  // Payment and order.
  String get continueText => 'Continue';
  String get paymentSuccess => 'Payment successful';
  String get paymentPending => 'Payment pending';
  String get paymentPendingMessage =>
      'Your payment has not been confirmed yet.';
  String get paymentFailed => 'Payment failed';
  String get changePaymentMethod => 'Change payment method';
  String get amountPaid => 'Amount paid';
  String get reference => 'Reference';
  String get date => 'Date';
  String get orderConfirmed => 'Order confirmed';
  String get orderNumber => 'Order number';
  String get trackOrder => 'Track order';
  String get cancelOrder => 'Cancel order';
  String get cancelOrderTitle => 'Cancel this order?';
  String get keepOrder => 'Keep order';
  String get cancelReason => 'Why are you cancelling?';
  String get orderTracking => 'Order tracking';
  String get estimatedDelivery => 'Estimated delivery';
  String get stepCompleted => 'Completed';
  String get stepCurrent => 'In progress';
  String get stepUpcoming => 'Upcoming';

  // Reviews and account.
  String get writeReview => 'Write a review';
  String get rateProduct => 'Rate this product';
  String get reviewHint => 'Tell others what you think';
  String get loginRequired => 'Sign in required';
  String get loginRequiredMessage => 'Sign in to continue.';
  String get logIn => 'Sign in';
  String get verifiedPurchase => 'Verified purchase';
  String get fieldRequired => 'This field is required';
  String ratingOf(String rating, String max) => '$rating out of $max stars';
  String reviewCount(String count) => '$count reviews';
}

/// Khmer texts.
class SmartDialogLocalizationsKm extends SmartDialogLocalizations {
  /// Khmer.
  const SmartDialogLocalizationsKm();

  @override
  String get ok => 'យល់ព្រម';
  @override
  String get cancel => 'បោះបង់';
  @override
  String get confirm => 'បញ្ជាក់';
  @override
  String get close => 'បិទ';
  @override
  String get done => 'រួចរាល់';
  @override
  String get apply => 'អនុវត្ត';
  @override
  String get reset => 'កំណត់ឡើងវិញ';
  @override
  String get retry => 'ព្យាយាមម្ដងទៀត';
  @override
  String get submit => 'បញ្ជូន';
  @override
  String get remove => 'ដកចេញ';
  @override
  String get allow => 'អនុញ្ញាត';
  @override
  String get notNow => 'ពេលក្រោយ';
  @override
  String get dismiss => 'បិទ';
  @override
  String get selected => 'បានជ្រើសរើស';
  @override
  String get loading => 'កំពុងផ្ទុក';
  @override
  String get success => 'ជោគជ័យ';
  @override
  String get error => 'មានបញ្ហាកើតឡើង';
  @override
  String get warning => 'ការព្រមាន';
  @override
  String get info => 'ព័ត៌មាន';
  @override
  String get emptyTitle => 'មិនទាន់មានអ្វីនៅទីនេះទេ';
  @override
  String get noResults => 'រកមិនឃើញលទ្ធផល';
  @override
  String get loadMoreFailed => 'មិនអាចផ្ទុកបន្ថែមបានទេ';
  @override
  String get dragHandle => 'ដងអូស';
  @override
  String get expand => 'ពង្រីក';
  @override
  String get collapse => 'បង្រួម';
  @override
  String get search => 'ស្វែងរក';
  @override
  String get clearSearch => 'សម្អាតការស្វែងរក';
  @override
  String get filters => 'តម្រង';
  @override
  String get sortBy => 'តម្រៀបតាម';
  @override
  String get priceRange => 'ចន្លោះតម្លៃ';
  @override
  String selectedCount(int count) => 'បានជ្រើសរើស $count';
  @override
  String get addToCart => 'ដាក់ចូលកន្ត្រក';
  @override
  String get addedToCart => 'បានដាក់ចូលកន្ត្រក';
  @override
  String get viewCart => 'មើលកន្ត្រក';
  @override
  String get continueShopping => 'បន្តទិញទំនិញ';
  @override
  String get viewDetails => 'មើលព័ត៌មានលម្អិត';
  @override
  String get selectOptions => 'ជ្រើសរើសជម្រើស';
  @override
  String get quantity => 'ចំនួន';
  @override
  String get decreaseQuantity => 'បន្ថយចំនួន';
  @override
  String get increaseQuantity => 'បន្ថែមចំនួន';
  @override
  String get addToWishlist => 'រក្សាទុកក្នុងបញ្ជីចង់បាន';
  @override
  String get removeFromWishlist => 'ដកចេញពីបញ្ជីចង់បាន';
  @override
  String get addedToWishlist => 'បានរក្សាទុកក្នុងបញ្ជីចង់បាន';
  @override
  String get removedFromWishlist => 'បានដកចេញពីបញ្ជីចង់បាន';
  @override
  String get unavailableCombination => 'មិនមានជម្រើសនេះទេ';
  @override
  String get inStock => 'មានក្នុងស្តុក';
  @override
  String get outOfStock => 'អស់ពីស្តុក';
  @override
  String get preorder => 'កុម្ម៉ង់ទុកមុន';
  @override
  String get notifyMe => 'ជូនដំណឹងខ្ញុំ';
  @override
  String get flashSale => 'បញ្ចុះតម្លៃពិសេស';
  @override
  String get saleEnded => 'ការបញ្ចុះតម្លៃនេះបានបញ្ចប់ហើយ';
  @override
  String get endsIn => 'បញ្ចប់ក្នុងរយៈពេល';
  @override
  String get shopNow => 'ទិញឥឡូវនេះ';
  @override
  String get priceChanged => 'តម្លៃបានផ្លាស់ប្ដូរ';
  @override
  String get previousPrice => 'តម្លៃមុន';
  @override
  String get newPrice => 'តម្លៃថ្មី';
  @override
  String get acceptPrice => 'យល់ព្រមតម្លៃថ្មី';
  @override
  String get originalPrice => 'តម្លៃដើម';
  @override
  String get discount => 'បញ្ចុះតម្លៃ';
  @override
  String lowStock(int count) => 'នៅសល់តែ $count';
  @override
  String percentOff(String percent) => 'បញ្ចុះ $percent';
  @override
  String imageOf(int index, int count) => 'រូបភាពទី $index នៃ $count';
  @override
  String get cart => 'កន្ត្រក';
  @override
  String get cartEmpty => 'កន្ត្រករបស់អ្នកទទេ';
  @override
  String get removeItemTitle => 'ដកទំនិញនេះចេញ?';
  @override
  String get moveToWishlist => 'ផ្លាស់ទៅបញ្ជីចង់បាន';
  @override
  String get coupon => 'គូប៉ុង';
  @override
  String get coupons => 'គូប៉ុង';
  @override
  String get couponCode => 'លេខកូដគូប៉ុង';
  @override
  String get checkout => 'ទូទាត់';
  @override
  String get subtotal => 'សរុបរង';
  @override
  String get shipping => 'ការដឹកជញ្ជូន';
  @override
  String get tax => 'ពន្ធ';
  @override
  String get total => 'សរុប';
  @override
  String get free => 'ឥតគិតថ្លៃ';
  @override
  String get orderSummary => 'សង្ខេបការបញ្ជាទិញ';
  @override
  String get placeOrder => 'បញ្ជាទិញ';
  @override
  String get paymentMethod => 'វិធីបង់ប្រាក់';
  @override
  String get shippingMethod => 'វិធីដឹកជញ្ជូន';
  @override
  String get shippingAddress => 'អាសយដ្ឋានដឹកជញ្ជូន';
  @override
  String get addAddress => 'បន្ថែមអាសយដ្ឋាន';
  @override
  String get defaultLabel => 'លំនាំដើម';
  @override
  String get edit => 'កែសម្រួល';
  @override
  String itemCount(int count) => 'ទំនិញ $count';
  @override
  String get continueText => 'បន្ត';
  @override
  String get paymentSuccess => 'ការបង់ប្រាក់បានជោគជ័យ';
  @override
  String get paymentPending => 'ការបង់ប្រាក់កំពុងរង់ចាំ';
  @override
  String get paymentPendingMessage =>
      'ការបង់ប្រាក់របស់អ្នកមិនទាន់បានបញ្ជាក់ទេ។';
  @override
  String get paymentFailed => 'ការបង់ប្រាក់បរាជ័យ';
  @override
  String get changePaymentMethod => 'ប្ដូរវិធីបង់ប្រាក់';
  @override
  String get amountPaid => 'ចំនួនទឹកប្រាក់បានបង់';
  @override
  String get reference => 'លេខយោង';
  @override
  String get date => 'កាលបរិច្ឆេទ';
  @override
  String get orderConfirmed => 'ការបញ្ជាទិញបានបញ្ជាក់';
  @override
  String get orderNumber => 'លេខបញ្ជាទិញ';
  @override
  String get trackOrder => 'តាមដានការបញ្ជាទិញ';
  @override
  String get cancelOrder => 'បោះបង់ការបញ្ជាទិញ';
  @override
  String get cancelOrderTitle => 'បោះបង់ការបញ្ជាទិញនេះ?';
  @override
  String get keepOrder => 'រក្សាការបញ្ជាទិញ';
  @override
  String get cancelReason => 'ហេតុអ្វីបានជាអ្នកបោះបង់?';
  @override
  String get orderTracking => 'តាមដានការបញ្ជាទិញ';
  @override
  String get estimatedDelivery => 'ថ្ងៃប៉ាន់ស្មានដឹកជញ្ជូន';
  @override
  String get stepCompleted => 'បានបញ្ចប់';
  @override
  String get stepCurrent => 'កំពុងដំណើរការ';
  @override
  String get stepUpcoming => 'បន្ទាប់';
  @override
  String get writeReview => 'សរសេរមតិ';
  @override
  String get rateProduct => 'វាយតម្លៃទំនិញនេះ';
  @override
  String get reviewHint => 'ប្រាប់អ្នកដទៃពីយោបល់របស់អ្នក';
  @override
  String get loginRequired => 'ត្រូវចូលគណនី';
  @override
  String get loginRequiredMessage => 'សូមចូលគណនីដើម្បីបន្ត។';
  @override
  String get logIn => 'ចូលគណនី';
  @override
  String get verifiedPurchase => 'បានទិញពិតប្រាកដ';
  @override
  String get fieldRequired => 'ត្រូវបំពេញចន្លោះនេះ';
  @override
  String ratingOf(String rating, String max) => 'ផ្កាយ $rating នៃ $max';
  @override
  String reviewCount(String count) => 'មតិ $count';
}

/// Loads [SmartDialogLocalizations].
class SmartDialogLocalizationsDelegate
    extends LocalizationsDelegate<SmartDialogLocalizations> {
  /// Creates a delegate. [translations] adds languages, or replaces the
  /// built-in ones, by language code.
  const SmartDialogLocalizationsDelegate({this.translations = const {}});

  /// Texts by language code, such as `fr`.
  final Map<String, SmartDialogLocalizations> translations;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<SmartDialogLocalizations> load(Locale locale) => SynchronousFuture(
    translations[locale.languageCode] ??
        SmartDialogLocalizations._builtIn(locale),
  );

  @override
  bool shouldReload(SmartDialogLocalizationsDelegate old) =>
      !mapEquals(old.translations, translations);
}
