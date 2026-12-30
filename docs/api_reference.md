# API reference

Every public type with its purpose. For all members and parameters, generate the full
reference from the source, where each public member is documented:

```bash
dart doc
open doc/api/index.html
```

In an editor, the same text appears when you hover over a name.

## Opening popups

| Type | |
| --- | --- |
| `SmartSheetController` | Moves and closes a sheet from code. |
| `SmartSnapPoints` | Heights a sheet snaps to, as shares of the available height. |
| `SmartSheetOptions` | How a sheet is presented. |
| `SmartSheetWidget` | Base class of all bottom sheets. |
| `SmartPopup` | Closes and inspects popups. |
| `SmartPopupHost` | Connects the content of a popup to whatever shows it. |
| `SmartPopupController` | A handle on a popup that the host app closes, such as a loading dialog. |
| `SmartDialogOptions` | How a dialog is presented. |
| `SmartDialogWidget` | Base class of all dialogs. |
| `SmartDialog` | Opens dialogs. |
| `SmartPaymentNextStep` | What people want to do after `SmartDialog.paymentResult`. |

### Functions

| Function | Returns | |
| --- | --- | --- |
| `SmartDialog.show` | `Future<T?>` | Shows a message with any actions. |
| `SmartDialog.confirm` | `Future<bool>` | Asks a yes-or-no question. |
| `SmartDialog.success` | `Future<bool?>` | Reports a success. |
| `SmartDialog.error` | `Future<bool?>` | Reports an error. |
| `SmartDialog.warning` | `Future<bool?>` | Warns about something. |
| `SmartDialog.info` | `Future<bool?>` | Informs about something. |
| `SmartDialog.input` | `Future<String?>` | Asks for a line of text. |
| `SmartDialog.badge` | `Future<bool?>` | Shows a message with a badge on the top edge and round, coloured buttons. |
| `SmartDialog.header` | `Future<bool?>` | Shows a message below a coloured header with an animated icon. |
| `SmartDialog.loading` | `SmartPopupController<void>` | Shows a loading dialog and returns a controller to close it. |
| `SmartDialog.whileLoading` | `Future<T>` | Shows a loading dialog while `task` runs, and returns its result. |
| `SmartDialog.progress` | `SmartPopupController<void>` | Shows a progress dialog and returns a controller to close it. |
| `SmartDialog.custom` | `Future<T?>` | Shows your own content. |
| `SmartDialog.fullscreen` | `Future<T?>` | Shows your own content over the whole screen. |
| `SmartDialog.showData` | `Future<Object?>` | Shows an object you already have. |
| `SmartDialog.async` | `Future<Object?>` | Opens at once and shows the data when `fetch` completes. |
| `SmartDialog.stream` | `Future<Object?>` | Shows the latest value of `stream` until the dialog closes. |
| `SmartDialog.listenable` | `Future<Object?>` | Rebuilds the content when `listenable`, such as a `ValueNotifier` or `ChangeNotifier`, changes. |
| `SmartDialog.paymentResult` | `Future<SmartPaymentNextStep?>` | Shows the dialog that fits the outcome of a payment. |
| `SmartBottomSheet.show` | `Future<T?>` | Shows a sheet with your own content. |
| `SmartBottomSheet.showData` | `Future<Object?>` | Shows a sheet for an object you already have. |
| `SmartBottomSheet.async` | `Future<Object?>` | Shows a sheet at once and fills it when `fetch` completes. |
| `SmartBottomSheet.stream` | `Future<Object?>` | Shows a sheet that follows `stream`. |
| `SmartBottomSheet.listenable` | `Future<Object?>` | Shows a sheet that rebuilds when `listenable` changes. |
| `SmartBottomSheet.select` | `Future<T?>` | Lets people choose one of `items`. |
| `SmartBottomSheet.multiSelect` | `Future<List<T>?>` | Lets people choose any number of `items`. |

## Dialogs

| Type | |
| --- | --- |
| `SmartDataDialog` | A dialog that opens at once and shows data of type `D` as it arrives, with a result of type `R`. |
| `SmartCouponDialog` | Lets people choose a coupon or enter a code. |
| `SmartCheckoutDialog` | Shows an order for a last check. |
| `SmartPaymentDialog` | Lets people choose how to pay. |
| `SmartShippingDialog` | Lets people choose how an order is shipped. |
| `SmartAddressDialog` | Lets people choose a delivery address. |
| `SmartOrderNextStep` | What people want to do after an order is done. |
| `SmartPaymentSuccessDialog` | Tells that a payment succeeded. |
| `SmartPaymentFailedAction` | What to do after a payment failed. |
| `SmartPaymentFailedDialog` | Tells that a payment did not succeed. |
| `SmartOrderConfirmationDialog` | Tells that an order was accepted. |
| `SmartOrderCancelDialog` | Asks why an order is cancelled. |
| `SmartOrderTrackingDialog` | Shows the progress of an order. |
| `SmartReviewDialog` | Asks for a rating with a text. |
| `SmartRatingDialog` | Asks for a rating without a text. |
| `SmartLoginRequiredDialog` | Asks to sign in before going on. |
| `SmartProductDialog` | Shows a product with all its details, options and quantity. |
| `SmartProductQuickViewDialog` | Shows the most important facts of a product, with a button for more. |
| `SmartProductVariantDialog` | Lets people choose the options and quantity of a product. |
| `SmartAddToCartAction` | What people want to do after adding something to the cart. |
| `SmartAddToCartDialog` | Tells that a product is in the cart. |
| `SmartRemoveCartAction` | What to do with an item instead of keeping it in the cart. |
| `SmartRemoveCartDialog` | Asks before an item is removed from the cart. |
| `SmartQuantityDialog` | Asks for a quantity. |
| `SmartWishlistDialog` | Tells that a product was put on or taken off the wishlist. |
| `SmartDiscountDialog` | Tells about a discount. |
| `SmartFlashSaleDialog` | Tells about a sale that ends soon, with a countdown. |
| `SmartStockStatusDialog` | Tells about the availability of a product. |
| `SmartPriceChangeDialog` | Tells that a price has changed since the product was put in the cart. |
| `SmartFeedbackDialog` | Base of the dialogs that report something. |
| `SmartSuccessDialog` | Reports a success with an animated checkmark. |
| `SmartErrorDialog` | Reports an error. |
| `SmartWarningDialog` | Warns about something. |
| `SmartInfoDialog` | Informs about something. |
| `SmartBadgeDialog` | A message with a bright badge on its top edge and round, coloured buttons. |
| `SmartHeaderDialog` | A message below a coloured header with an animated icon. |
| `SmartLoadingDialog` | Shows that something is running. |
| `SmartProgressDialog` | Shows how far something is. |
| `SmartDialogFrame` | The standard layout of a dialog: icon, title, message, content, actions. |
| `SmartToneIcon` | A round, tinted icon for the top of a popup. |
| `SmartAlertDialog` | A dialog with a title, a message, optional content and any actions. |
| `SmartConfirmDialog` | Asks a yes-or-no question. |
| `SmartInputDialog` | Asks for a line of text. |
| `SmartPermissionDialog` | Explains why a permission is needed, before the system asks for it. |
| `SmartCustomDialog` | A dialog with your own content. |
| `SmartFullscreenDialog` | A dialog with your own content that covers the screen. |
| `SmartGlassDialog` | A dialog with your own content that is always drawn as glass. |

## Bottom sheets

| Type | |
| --- | --- |
| `SmartDataSheet` | A sheet that opens at once and shows data of type `D` as it arrives, with a result of type `R`. |
| `SmartCartSheet` | Shows the cart. |
| `SmartCouponSheet` | Lets people choose a coupon or enter a code. |
| `SmartCheckoutSheet` | Shows an order for a last check. |
| `SmartPaymentMethodSheet` | Lets people choose how to pay. |
| `SmartShippingMethodSheet` | Lets people choose how an order is shipped. |
| `SmartAddressSheet` | Lets people choose a delivery address. |
| `SmartOrderTrackingSheet` | Shows the progress of an order. |
| `SmartReviewSheet` | Asks for a rating with a text. |
| `SmartProductSheet` | Shows a product with all its details, options and quantity. |
| `SmartProductVariantSheet` | Lets people choose the options and quantity of a product. |
| `SmartBottomSheet` | A bottom sheet with your own content, and the entry point for showing sheets. |
| `SmartFloatingSheet` | A sheet that keeps a distance to the edges of the screen. |
| `SmartGlassSheet` | A sheet that is always drawn as glass. |
| `SmartDraggableSheet` | A sheet with collapsed, medium and expanded snap points. |
| `SmartExpandableSheet` | A sheet that opens at half height and expands when dragged up. |
| `SmartFullscreenSheet` | A sheet that covers the screen below the status bar. |
| `SmartAdaptiveSheet` | A bottom sheet on phones, a centred panel on tablets and a side panel in desktop-sized windows. |
| `SmartSheetAction` | One entry of a `SmartActionSheet`. |
| `SmartActionSheet` | A menu of actions. |
| `SmartSheetFrame` | The standard layout of a sheet: handle, header, content, footer. |
| `SmartSearchField` | A search field with a clear button. |
| `SmartSelectionSheet` | Lets people choose one item. |
| `SmartMultiSelectionSheet` | Lets people choose several items, and returns them when done. |
| `SmartSearchSheet` | A tall sheet with a search field. |
| `SmartSortSheet` | Lets people choose the order of a list. |
| `SmartFilterOption` | A choice within a `SmartFilterGroup`. |
| `SmartFilterGroup` | A titled group of options. |
| `SmartFilterSelection` | The chosen filters. |
| `SmartFilterSheet` | Lets people filter a list by options and price. |

## Dynamic data

| Type | |
| --- | --- |
| `SmartContentBuilder` | Builds the content for `data`. |
| `SmartErrorBuilder` | Builds the error state. |
| `SmartStateBuilders` | One builder for each state of the data. |
| `SmartStateView` | Shows a `SmartDataState` that comes from anywhere, such as a bloc, a provider or a `SmartDataController`. |
| `SmartDataBuilder` | Shows the state of a `SmartDataController` owned by the app. |
| `SmartAsyncView` | Loads data and shows it, without a controller to manage. |
| `SmartDataController` | Loads data from a future, a stream or a listenable, and holds its state. |
| `SmartSearchController` | Searches a list, locally or on a server, after the typing has paused. |
| `SmartPagedListView` | A lazily built list that loads the next page while scrolling, with pull-to-refresh. |
| `SmartPageRequest` | What to fetch for one page. |
| `SmartPage` | One page of a list. |
| `SmartPaginationController` | Loads a list page by page, with search, filter and refresh. |
| `SmartDataState` | Where data is in its life: loading, shown, refreshing, failed and so on. |
| `SmartDataInitial` | Nothing was requested yet. |
| `SmartDataLoading` | The first request is running. |
| `SmartDataSuccess` | There is data. |
| `SmartDataEmpty` | The request succeeded without anything to show. |
| `SmartDataFailure` | The request failed. |
| `SmartDataRefreshing` | New data is being fetched while the old data is shown. |
| `SmartDataLoadingMore` | More data is being added to the end. |
| `SmartDataSubmitting` | A change is being sent. |
| `SmartDataSubmitSuccess` | A change was accepted. |
| `SmartDataSubmitFailure` | A change was not accepted. |

## Product

| Type | |
| --- | --- |
| `SmartImage` | A picture that is decoded at the size it is shown, with a skeleton while it loads and an icon when it fails. |
| `SmartProductController` | Keeps track of the chosen options and quantity of a product. |
| `SmartProductAdapter` | Turns your own product model into what the components display. |
| `SmartProductData` | What the product components display. |
| `SmartOption` | One value of a `SmartOptionGroup`, such as Red or XL. |
| `SmartOptionGroup` | Something that can be chosen, such as colour or size. |
| `SmartVariantData` | A combination of options that can be bought. |
| `SmartProductSelection` | The result of choosing a product: which variant and how many. |
| `SmartProductAction` | What to do with a chosen product. |
| `SmartPriceView` | A price, with the original price and the discount next to it. |
| `SmartDiscountBadge` | A badge such as "25% off". |
| `SmartStockBadge` | A badge that tells whether a product is available. |
| `SmartQuantityStepper` | Buttons to change a quantity. |
| `SmartColorSelector` | Colour swatches. |
| `SmartSizeSelector` | Buttons for sizes and other text options. |
| `SmartVariantSelector` | Selectors for all option groups of a product. |
| `SmartRatingView` | Rating stars, for showing or for choosing. |
| `SmartReviewCard` | A review by a customer. |
| `SmartProductImageGallery` | Pictures to swipe through, with dots. |
| `SmartWishlistButton` | A heart button that shows and changes the wishlist status. |
| `SmartProductCard` | A product in a grid or list. |

## Cart and checkout

| Type | |
| --- | --- |
| `SmartCartData` | The contents of a cart, for display. |
| `SmartCheckoutData` | Everything shown at the checkout. |
| `SmartCartItemData` | A line in the cart, for display. |
| `SmartCartItem` | A line of the cart, with a quantity stepper and a remove button. |
| `SmartPriceLineKind` | How a `SmartPriceLine` is shown. |
| `SmartPriceLine` | A line of a `SmartPriceBreakdown`. |
| `SmartPriceBreakdown` | Subtotal, discount, shipping, tax and total. |
| `SmartOrderSummary` | The items and prices of an order. |
| `SmartCouponInput` | A field to enter a coupon code. |
| `SmartCoupon` | A coupon, for display. |
| `SmartAddress` | A delivery address, for display. |
| `SmartShippingMethod` | A way to ship an order, for display. |
| `SmartPaymentMethod` | A way to pay, for display. |
| `SmartPaymentMethodTile` | A payment method to choose. |
| `SmartPaymentResult` | The outcome of a payment, as reported by the host app. |
| `SmartPaymentConfirmed` | The payment is confirmed. |
| `SmartPaymentPending` | The payment has been started, but its outcome is not known yet. |
| `SmartPaymentDeclined` | The payment did not succeed. |
| `SmartShippingMethodTile` | A shipping method to choose. |
| `SmartAddressCard` | An address, to show or to choose. |

## Orders

| Type | |
| --- | --- |
| `SmartOrderStepStatus` | Whether a step of an order has happened. |
| `SmartOrderStep` | A step of an order, such as "Shipped". |
| `SmartOrderTimeline` | The progress of an order from top to bottom. |
| `SmartReviewDraft` | A review that has been written but not sent. |

## Theme and styles

| Type | |
| --- | --- |
| `SmartColorTokens` | Colours used by every component. |
| `SmartTypographyTokens` | Fonts and text styles. |
| `SmartSpacingTokens` | Distances between and inside components. |
| `SmartRadiusTokens` | Corner radii. |
| `SmartShadowTokens` | Shadows, from subtle to strong. |
| `SmartGlass` | A glass surface drawn with Flutter's own blur, gradients and shadows. |
| `SmartSurfaceResolver` | Describes the surface of a popup for the current theme. |
| `SmartSurfaceSpec` | What the surface of a popup looks like. |
| `SmartPopupStyle` | A visual style for dialogs and sheets. |
| `SmartSurface` | The background of a dialog or sheet, drawn in a `SmartPopupStyle`. |
| `SmartGlassTheme` | Look of glass surfaces. |
| `SmartPriceFormatter` | Formats `amount` in `currencyCode`, or as a plain number without one. |
| `SmartBackdrop` | The area behind a popup. |
| `SmartDialogTheme` | Defaults for dialogs. |
| `SmartBottomSheetTheme` | Defaults for bottom sheets. |
| `SmartAnimationTheme` | Defaults for movement and haptics. |
| `SmartPopupTheme` | Look and behaviour of every component in the package. |
| `SmartResolvedTheme` | A `SmartPopupTheme` with its colours and text styles resolved for a place in the widget tree. |
| `SmartPopupScope` | Overrides the theme or style for a part of the widget tree. |

## Animation

| Type | |
| --- | --- |
| `SmartAnimationType` | How a popup moves while it appears and disappears. |
| `SmartAnimation` | A popup animation: a movement, its curve and its duration. |
| `SmartSpringCurve` | A critically or under-damped spring that settles at the end of the animation. |
| `SmartEntrance` | Fades and lifts its child in once, optionally after its siblings. |
| `SmartExpandable` | Expands and collapses its child. |
| `SmartAnimatedValue` | Text that slides when its value changes. |
| `SmartCheckmark` | A checkmark that draws itself inside a circle. |
| `SmartPressEffect` | Shrinks its child slightly while `isPressed`. |

## Building blocks

| Type | |
| --- | --- |
| `SmartPopupAction` | A button of a popup that closes it with a typed result. |
| `SmartActionBar` | Lays out the buttons of a popup and runs their callbacks. |
| `SmartActionButton` | A button that shows progress while its callback runs. |
| `SmartSelectableTile` | A row that can be chosen, with a radio mark or a checkbox. |
| `SmartSkeleton` | Placeholder bars for content that is loading, with a shimmer. |
| `SmartBone` | One placeholder shape of a `SmartSkeleton`. |
| `SmartEmptyState` | Shown when there is nothing to show. |
| `SmartErrorState` | Shown when something failed. |
| `SmartTextField` | A text field that follows the popup theme. |

## Localization, responsive layout and accessibility

| Type | |
| --- | --- |
| `SmartAccessibility` | Accessibility helpers used by the components. |
| `SmartLiveRegion` | Reads its content out when it changes, without moving the focus. |
| `SmartDialogLocalizationsKm` | Khmer texts. |
| `SmartDialogLocalizationsDelegate` | Loads `SmartDialogLocalizations`. |
| `SmartFormat` | Formats numbers, prices and dates for the current locale. |
| `SmartWindowSize` | Width class of the window, following the Material 3 breakpoints. |

## Core

| Type | |
| --- | --- |
| `SmartDefaults` | Default values shared by the components. |
| `SmartDialogLayout` | Where a dialog is placed on the screen. |
| `SmartSheetLayout` | Where a bottom sheet is placed on the screen. |
| `SmartActionKind` | Visual weight of a button. |
| `SmartTone` | Meaning conveyed by a dialog, badge or icon. |
| `SmartStockStatus` | Availability of a product. |
| `SmartContextExtensions` | Shortcuts for building your own popup content. |
| `SmartDebouncer` | Runs only the last of several calls that follow each other quickly. |
