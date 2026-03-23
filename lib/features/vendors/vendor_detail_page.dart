// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:url_launcher/url_launcher.dart';
// // import 'package:share_plus/share_plus.dart';

// import '../../core/responsive/responsive_breakpoints.dart';
// import '../../core/theme/premium_theme.dart';
// import '../../core/models/vendor_detail_model.dart';
// import '../../core/models/review_model.dart';
// import '../../core/providers/api_provider.dart';
// import '../../core/util/global_keyboard_scroll_handler.dart';
// import '../../core/models/product_model.dart';
// import '../../shared/widgets/network_circle_avatar.dart';

// class VendorDetailPage extends ConsumerStatefulWidget {
//   final String vendorId;
//   final int? moduleId;

//   const VendorDetailPage({super.key, required this.vendorId, this.moduleId});

//   @override
//   ConsumerState<VendorDetailPage> createState() => _VendorDetailPageState();
// }

// class _VendorDetailPageState extends ConsumerState<VendorDetailPage>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;
//   String _itemsMode = 'latest';
//   final TextEditingController _searchCtrl = TextEditingController();
//   final ScrollController _scrollController = ScrollController();
//   final FocusNode _keyboardFocusNode = FocusNode();
//   static const double _scrollStep = 100.0;

//   // For continuous scrolling when key is held down
//   Timer? _scrollTimer;
//   LogicalKeyboardKey? _pressedKey;
//   static const Duration _initialScrollDelay = Duration(milliseconds: 300);
//   static const Duration _continuousScrollInterval = Duration(milliseconds: 50);

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 3, vsync: this);
//     _setupKeyboardNavigation();
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     // Request focus after dependencies change (ensures widget tree is built)
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (mounted) {
//         _requestFocusWithRetry();
//       }
//     });
//   }

//   void _requestFocusWithRetry({int retries = 3}) {
//     if (!mounted) return;

//     // Try to request focus immediately
//     if (_keyboardFocusNode.canRequestFocus) {
//       _keyboardFocusNode.requestFocus();
//     }

//     // Retry if focus wasn't gained (common in production builds)
//     if (retries > 0 && !_keyboardFocusNode.hasFocus) {
//       Future.delayed(const Duration(milliseconds: 100), () {
//         if (mounted) {
//           _requestFocusWithRetry(retries: retries - 1);
//         }
//       });
//     }
//   }

//   @override
//   void dispose() {
//     _stopContinuousScroll();
//     _tabController.dispose();
//     _searchCtrl.dispose();
//     _scrollController.dispose();
//     _keyboardFocusNode.dispose();
//     KeyboardController.onUp = null;
//     KeyboardController.onDown = null;
//     KeyboardController.onLeft = null;
//     KeyboardController.onRight = null;
//     super.dispose();
//   }

//   void _stopContinuousScroll() {
//     _scrollTimer?.cancel();
//     _scrollTimer = null;
//     _pressedKey = null;
//   }

//   void _startContinuousScroll(LogicalKeyboardKey key, double scrollDelta) {
//     // Stop any existing scroll
//     _stopContinuousScroll();

//     _pressedKey = key;

//     // First scroll immediately
//     _performScroll(scrollDelta);

//     // Then start continuous scrolling after initial delay
//     _scrollTimer = Timer(_initialScrollDelay, () {
//       if (_pressedKey == key && mounted) {
//         // Start repeating timer for continuous scroll
//         _scrollTimer = Timer.periodic(_continuousScrollInterval, (timer) {
//           if (_pressedKey != key || !mounted) {
//             timer.cancel();
//             _stopContinuousScroll();
//             return;
//           }
//           _performScroll(scrollDelta);
//         });
//       }
//     });
//   }

//   void _performScroll(double scrollDelta) {
//     if (!mounted || !_scrollController.hasClients) return;

//     if (!_scrollController.position.hasContentDimensions) return;

//     final newOffset = (_scrollController.offset + scrollDelta).clamp(
//       0.0,
//       _scrollController.position.maxScrollExtent,
//     );

//     if (newOffset != _scrollController.offset) {
//       _scrollController.jumpTo(
//         newOffset,
//       ); // Use jumpTo for continuous scrolling (smoother)
//     } else {
//       // Reached boundary, stop scrolling
//       _stopContinuousScroll();
//     }
//   }

//   KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
//     if (event is KeyDownEvent) {
//       if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
//         _startContinuousScroll(LogicalKeyboardKey.arrowUp, -_scrollStep);
//         // Also trigger immediate scroll via handler for backward compatibility
//         KeyboardController.up();
//         return KeyEventResult.handled;
//       } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
//         _startContinuousScroll(LogicalKeyboardKey.arrowDown, _scrollStep);
//         // Also trigger immediate scroll via handler for backward compatibility
//         KeyboardController.down();
//         return KeyEventResult.handled;
//       } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
//         _startContinuousScroll(LogicalKeyboardKey.arrowLeft, -_scrollStep);
//         // Also trigger immediate scroll via handler for backward compatibility
//         KeyboardController.left();
//         return KeyEventResult.handled;
//       } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
//         _startContinuousScroll(LogicalKeyboardKey.arrowRight, _scrollStep);
//         // Also trigger immediate scroll via handler for backward compatibility
//         KeyboardController.right();
//         return KeyEventResult.handled;
//       }
//     } else if (event is KeyUpEvent) {
//       // Stop continuous scrolling when key is released
//       if (event.logicalKey == LogicalKeyboardKey.arrowUp ||
//           event.logicalKey == LogicalKeyboardKey.arrowDown ||
//           event.logicalKey == LogicalKeyboardKey.arrowLeft ||
//           event.logicalKey == LogicalKeyboardKey.arrowRight) {
//         if (_pressedKey == event.logicalKey) {
//           _stopContinuousScroll();
//         }
//         return KeyEventResult.handled;
//       }
//     }
//     return KeyEventResult.ignored;
//   }

//   void _setupKeyboardNavigation() {
//     KeyboardController.onUp = () {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (_scrollController.hasClients &&
//             _scrollController.position.hasContentDimensions) {
//           final newOffset = (_scrollController.offset - _scrollStep).clamp(
//             0.0,
//             _scrollController.position.maxScrollExtent,
//           );
//           if (newOffset != _scrollController.offset) {
//             _scrollController.animateTo(
//               newOffset,
//               duration: const Duration(milliseconds: 300),
//               curve: Curves.easeOut,
//             );
//           }
//         }
//       });
//     };

//     KeyboardController.onDown = () {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (_scrollController.hasClients &&
//             _scrollController.position.hasContentDimensions) {
//           final newOffset = (_scrollController.offset + _scrollStep).clamp(
//             0.0,
//             _scrollController.position.maxScrollExtent,
//           );
//           if (newOffset != _scrollController.offset) {
//             _scrollController.animateTo(
//               newOffset,
//               duration: const Duration(milliseconds: 300),
//               curve: Curves.easeOut,
//             );
//           }
//         }
//       });
//     };

//     KeyboardController.onLeft = () {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (_scrollController.hasClients &&
//             _scrollController.position.hasContentDimensions) {
//           final newOffset = (_scrollController.offset - _scrollStep).clamp(
//             0.0,
//             _scrollController.position.maxScrollExtent,
//           );
//           if (newOffset != _scrollController.offset) {
//             _scrollController.animateTo(
//               newOffset,
//               duration: const Duration(milliseconds: 300),
//               curve: Curves.easeOut,
//             );
//           }
//         }
//       });
//     };

//     KeyboardController.onRight = () {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (_scrollController.hasClients &&
//             _scrollController.position.hasContentDimensions) {
//           final newOffset = (_scrollController.offset + _scrollStep).clamp(
//             0.0,
//             _scrollController.position.maxScrollExtent,
//           );
//           if (newOffset != _scrollController.offset) {
//             _scrollController.animateTo(
//               newOffset,
//               duration: const Duration(milliseconds: 300),
//               curve: Curves.easeOut,
//             );
//           }
//         }
//       });
//     };
//   }

//   // Helper function to create slug from vendor name
//   String _createSlug(String name) {
//     return name
//         .toLowerCase()
//         .replaceAll(RegExp(r'[^\w\s-]'), '') // Remove special characters
//         .replaceAll(RegExp(r'\s+'), '-') // Replace spaces with hyphens
//         .replaceAll(RegExp(r'-+'), '-') // Replace multiple hyphens with single
//         .trim();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final padding = ResponsiveBreakpoints.getHorizontalPadding(context);
//     final isMobile = ResponsiveBreakpoints.isMobile(context);
//     final isDesktop = ResponsiveBreakpoints.isDesktop(context);
//     final double tabHeight =
//         isMobile ? MediaQuery.of(context).size.height * 0.85 : 820.0;

//     final detailAsync = ref.watch(
//       vendorDetailProvider(
//         VendorDetailArgs(id: widget.vendorId, moduleId: widget.moduleId),
//       ),
//     );

//     return detailAsync.when(
//       loading:
//           () => Scaffold(
//             body: Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const CircularProgressIndicator(
//                     strokeWidth: 3,
//                     valueColor: AlwaysStoppedAnimation<Color>(
//                       PremiumTheme.primaryRed,
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//                   Text(
//                     'Loading vendor details...',
//                     style: Theme.of(
//                       context,
//                     ).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//       error:
//           (e, stackTrace) => Scaffold(
//             appBar: AppBar(
//               backgroundColor: Colors.white,
//               elevation: 0,
//               leading: IconButton(
//                 icon: const Icon(
//                   Icons.arrow_back_rounded,
//                   color: PremiumTheme.darkBlack,
//                 ),
//                 onPressed: () => Navigator.of(context).pop(),
//               ),
//             ),
//             body: Center(
//               child: Padding(
//                 padding: const EdgeInsets.all(24.0),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
//                     const SizedBox(height: 16),
//                     Text(
//                       'Error loading vendor details',
//                       style: Theme.of(context).textTheme.headlineSmall
//                           ?.copyWith(fontWeight: FontWeight.w700),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'Please check your connection and try again.',
//                       style: Theme.of(
//                         context,
//                       ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
//                       textAlign: TextAlign.center,
//                     ),
//                     const SizedBox(height: 24),
//                     ElevatedButton.icon(
//                       onPressed: () {
//                         // Refresh the provider
//                         ref.invalidate(
//                           vendorDetailProvider(
//                             VendorDetailArgs(
//                               id: widget.vendorId,
//                               moduleId: widget.moduleId,
//                             ),
//                           ),
//                         );
//                       },
//                       icon: const Icon(Icons.refresh_rounded),
//                       label: const Text('Retry'),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: PremiumTheme.primaryRed,
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 24,
//                           vertical: 12,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//       data: (vendor) {
//         if (vendor == null) {
//           return Scaffold(
//             appBar: AppBar(
//               backgroundColor: Colors.white,
//               elevation: 0,
//               leading: IconButton(
//                 icon: const Icon(
//                   Icons.arrow_back_rounded,
//                   color: PremiumTheme.darkBlack,
//                 ),
//                 onPressed: () => Navigator.of(context).pop(),
//               ),
//             ),
//             body: Center(
//               child: Padding(
//                 padding: const EdgeInsets.all(24.0),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Icons.storefront_rounded,
//                       size: 64,
//                       color: Colors.grey[400],
//                     ),
//                     const SizedBox(height: 16),
//                     Text(
//                       'Vendor not found',
//                       style: Theme.of(context).textTheme.headlineSmall
//                           ?.copyWith(fontWeight: FontWeight.w700),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'The vendor details could not be loaded. This vendor may not exist or may have been removed.',
//                       style: Theme.of(
//                         context,
//                       ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
//                       textAlign: TextAlign.center,
//                     ),
//                     const SizedBox(height: 24),
//                     ElevatedButton.icon(
//                       onPressed: () => Navigator.of(context).pop(),
//                       icon: const Icon(Icons.arrow_back_rounded),
//                       label: const Text('Go Back'),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: PremiumTheme.primaryRed,
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 24,
//                           vertical: 12,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         }

//         // Use Focus widget with robust focus handling for production compatibility
//         // GestureDetector ensures focus is captured on user interaction (critical for production)
//         return Focus(
//           focusNode: _keyboardFocusNode,
//           autofocus: true,
//           canRequestFocus: true,
//           skipTraversal: false,
//           onKeyEvent: _handleKeyEvent,
//           child: GestureDetector(
//             // Ensure focus is captured on any user interaction (click/tap)
//             // This is critical in production where autofocus may be blocked by browsers
//             onTap: () {
//               if (!_keyboardFocusNode.hasFocus && mounted) {
//                 _keyboardFocusNode.requestFocus();
//               }
//             },
//             behavior: HitTestBehavior.translucent,
//             child: Scaffold(
//               body: CustomScrollView(
//                 controller: _scrollController,
//                 slivers: [
//                   _buildHeroHeader(vendor, isMobile),
//                   SliverToBoxAdapter(
//                     child: Center(
//                       child: ConstrainedBox(
//                         constraints: const BoxConstraints(maxWidth: 1200),
//                         child: Column(
//                           children: [
//                             const SizedBox(height: 40),
//                             Padding(
//                               padding: EdgeInsets.symmetric(
//                                 horizontal: padding,
//                               ),
//                               child: ConstrainedBox(
//                                 constraints: BoxConstraints(
//                                   maxWidth: isDesktop ? 1200 : double.infinity,
//                                 ),
//                                 child: _buildBodySections(
//                                   context: context,
//                                   vendor: vendor,
//                                   isMobile: isMobile,
//                                   tabHeight: tabHeight,
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(height: 80),
//                                         ],
//                                       ),
//                                     ),
//                     ),
//                   ),
//                 ],
//               ),
//               floatingActionButton: Container(
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(16),
//                   gradient: LinearGradient(
//                     colors: [
//                       PremiumTheme.primaryRed,
//                       PremiumTheme.primaryRed.withOpacity(0.9),
//                     ],
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: PremiumTheme.primaryRed.withOpacity(0.4),
//                       blurRadius: 20,
//                       offset: const Offset(0, 8),
//                   ),
//                 ],
//               ),
//                 child: FloatingActionButton.extended(
//                 onPressed: () => _launchPhone(vendor.phone),
//                   backgroundColor: Colors.transparent,
//                 foregroundColor: Colors.white,
//                   elevation: 0,
//                 icon: const Icon(Icons.phone_rounded, size: 22),
//                 label: Text(
//                   'Call ${vendor.phone}',
//                     style: const TextStyle(
//                       fontWeight: FontWeight.w800,
//                       fontSize: 15,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   String _coverImageForVendor(VendorDetailModel vendor) {
//     // Use only the store logo as the hero image
//     if (_hasValidImage(vendor.logoUrl)) {
//       return vendor.logoUrl.trim();
//     }
//     // Fallback dummy image if logo is missing/invalid
//     return 'https://dummyimage.com/1200x600/111827/ffffff&text=Store';
//   }

//   Widget _buildBodySections({
//     required BuildContext context,
//     required VendorDetailModel vendor,
//     required bool isMobile,
//     required double tabHeight,
//   }) {
//     final isWide = MediaQuery.of(context).size.width >= 960;

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (isWide)
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Expanded(
//                 flex: 3,
//                 child: _buildHighlightsSection(vendor, isMobile),
//               ),
//               const SizedBox(width: 32),
//               Expanded(
//                 flex: 2,
//                 child: _buildGalleryStrip(context, vendor),
//               ),
//             ],
//           )
//         else ...[
//           _buildGalleryStrip(context, vendor),
//           const SizedBox(height: 24),
//           _buildHighlightsSection(vendor, isMobile),
//         ],
//         const SizedBox(height: 40),
//         _buildTabBar(),
//         const SizedBox(height: 32),
//         SizedBox(
//           height: tabHeight,
//           child: TabBarView(
//             controller: _tabController,
//             children: [
//               _buildProductsTabSection(vendor, isMobile),
//               _buildAboutTab(vendor, isMobile),
//               _buildReviewsTab(vendor.reviews, isMobile),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   bool _hasValidImage(String? url) {
//     if (url == null) return false;
//     final trimmed = url.trim();
//     if (trimmed.isEmpty) return false;
//     final lower = trimmed.toLowerCase();
//     return lower != 'null' && lower != 'undefined';
//   }

//   Widget _buildHeroHeader(VendorDetailModel vendor, bool isMobile) {
//     return SliverAppBar(
//       expandedHeight: isMobile ? 580 : 650,
//       pinned: true,
//       stretch: true,
//       backgroundColor: const Color(0xFF0A0E27),
//       elevation: 0,
//       flexibleSpace: FlexibleSpaceBar(
//         stretchModes: const [StretchMode.fadeTitle, StretchMode.zoomBackground],
//         background: LayoutBuilder(
//           builder: (context, constraints) {
//             final isMobileBg = constraints.maxWidth < 720;
//             return Stack(
//           fit: StackFit.expand,
//           children: [
//                 // Modern gradient background with depth
//                 Container(
//                   decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                       colors: [
//                         const Color(0xFF0A0E27),
//                         const Color(0xFF1A1F3A),
//                         const Color(0xFF0F172A),
//                       ],
//                       stops: const [0.0, 0.5, 1.0],
//                       ),
//                     ),
//                   ),
//                 // Subtle radial gradient overlay for depth
//                 Container(
//                   decoration: BoxDecoration(
//                     gradient: RadialGradient(
//                       center: Alignment.topRight,
//                       radius: 1.2,
//                       colors: [
//                         PremiumTheme.primaryRed.withOpacity(0.08),
//                         Colors.transparent,
//                       ],
//                     ),
//                   ),
//                 ),
//                 // Store Logo - Prominently displayed with clean white background
//                 Positioned(
//                   top: isMobileBg ? 24 : 32,
//                   left: isMobileBg ? 20 : 32,
//                   child: Container(
//                     width: isMobileBg ? 140 : 180,
//                     height: isMobileBg ? 140 : 180,
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(24),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.4),
//                           blurRadius: 35,
//                           offset: const Offset(0, 12),
//                           spreadRadius: -3,
//                         ),
//                         BoxShadow(
//                           color: PremiumTheme.primaryRed.withOpacity(0.25),
//                           blurRadius: 25,
//                           offset: const Offset(0, 6),
//                         ),
//                       ],
//                     ),
//                     padding: EdgeInsets.all(isMobileBg ? 14 : 18),
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(16),
//                       child: CachedNetworkImage(
//                         imageUrl: _coverImageForVendor(vendor),
//                         fit: BoxFit.contain,
//                         filterQuality: FilterQuality.high,
//                         placeholder: (_, __) => Container(
//                           color: Colors.grey[50],
//                     child: Icon(
//                       Icons.storefront_rounded,
//                             size: isMobileBg ? 60 : 80,
//                             color: Colors.grey[400],
//                           ),
//                         ),
//                         errorWidget: (_, __, ___) => Container(
//                           color: Colors.grey[50],
//                           child: Icon(
//                             Icons.storefront_rounded,
//                             size: isMobileBg ? 60 : 80,
//                             color: Colors.grey[400],
//                           ),
//                 ),
//               ),
//             ),
//                   ),
//                 ),
//                 // Info panel with modern glassmorphism
//             Positioned(
//                   left: isMobileBg ? 16 : 240,
//               right: 16,
//               bottom: 20,
//                   top: isMobileBg ? 180 : 32,
//               child: _buildHeroInfoPanel(
//                 vendor: vendor,
//                 isMobile: isMobile,
//                 onCall: _launchPhone,
//                 onMail: _launchEmail,
//               ),
//             ),
//           ],
//             );
//           },
//         ),
//       ),
//     );
//   }

//   Widget _buildHeroInfoPanel({
//     required VendorDetailModel vendor,
//     required bool isMobile,
//     required void Function(String) onCall,
//     required void Function(String) onMail,
//   }) {
//     final rows = <_BusinessRow>[
//       _BusinessRow(
//         icon: Icons.phone_rounded,
//         label: 'Phone',
//         value: vendor.phone,
//         action: () => onCall(vendor.phone),
//       ),
//       _BusinessRow(
//         icon: Icons.email_rounded,
//         label: 'Email',
//         value: vendor.email,
//         action: () => onMail(vendor.email),
//       ),
//       if (vendor.website.isNotEmpty)
//         _BusinessRow(
//           icon: Icons.language_rounded,
//           label: 'Website',
//           value: vendor.website,
//           action: () => _launchWebsite(vendor.website),
//         ),
//     ];

//     return Container(
//       padding: EdgeInsets.all(isMobile ? 20 : 24),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             Colors.black.withOpacity(0.75),
//             Colors.black.withOpacity(0.9),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(24),
//         border: Border.all(
//           color: Colors.white.withOpacity(0.2),
//           width: 1.5,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.5),
//             blurRadius: 40,
//             offset: const Offset(0, 15),
//             spreadRadius: -5,
//           ),
//           BoxShadow(
//             color: PremiumTheme.primaryRed.withOpacity(0.15),
//             blurRadius: 30,
//             offset: const Offset(0, 10),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             vendor.name,
//             style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//               color: Colors.white,
//                         fontSize: isMobile ? 24 : 34,
//                         fontWeight: FontWeight.w900,
//                         letterSpacing: -0.6,
//                         height: 1.1,
//                         shadows: [
//                           Shadow(
//                             color: Colors.black.withOpacity(0.4),
//                             blurRadius: 8,
//                             offset: const Offset(0, 2),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               if (vendor.verified)
//                 Container(
//                   margin: const EdgeInsets.only(left: 12),
//                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [
//                         Colors.green.withOpacity(0.2),
//                         Colors.green.withOpacity(0.1),
//                       ],
//                     ),
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(
//                       color: Colors.green.withOpacity(0.4),
//                       width: 1.5,
//                     ),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(
//                         Icons.verified_rounded,
//                         color: Colors.green[300],
//                         size: 16,
//                       ),
//                       const SizedBox(width: 4),
//                       Text(
//                         'Verified',
//                         style: TextStyle(
//                           color: Colors.green[300],
//                           fontSize: 11,
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [
//                       Colors.amber.withOpacity(0.25),
//                       Colors.amber.withOpacity(0.15),
//                     ],
//                   ),
//                   borderRadius: BorderRadius.circular(10),
//                   border: Border.all(
//                     color: Colors.amber.withOpacity(0.3),
//                     width: 1,
//                   ),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const Icon(
//                       Icons.star_rounded,
//                       color: Colors.amber,
//                       size: 18,
//                     ),
//                     const SizedBox(width: 6),
//                     Text(
//                       '${vendor.rating.toStringAsFixed(1)}',
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.w800,
//                         fontSize: 14,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Text(
//                 '${vendor.totalReviews} reviews',
//                 style: TextStyle(
//                   color: Colors.white.withOpacity(0.85),
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Text(
//             vendor.shortDescription,
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.85),
//               height: 1.6,
//               fontSize: isMobile ? 14 : 15,
//               fontWeight: FontWeight.w500,
//             ),
//             maxLines: isMobile ? 2 : 3,
//             overflow: TextOverflow.ellipsis,
//           ),
//           const SizedBox(height: 16),
//           // Quick stats – optimized for mobile
//           Wrap(
//             spacing: 8,
//             runSpacing: 8,
//             children: [
//               _HeroStatChip(
//                 icon: Icons.star_rounded,
//                 label: 'Rating',
//                 value: vendor.rating.toStringAsFixed(1),
//                 isMobile: isMobile,
//               ),
//               _HeroStatChip(
//                 icon: Icons.reviews_rounded,
//                 label: 'Reviews',
//                 value: '${vendor.totalReviews}',
//                 isMobile: isMobile,
//               ),
//               _HeroStatChip(
//                 icon: Icons.inventory_2_rounded,
//                 label: 'Products',
//                 value: '${vendor.productCount}',
//                 isMobile: isMobile,
//               ),
//               _HeroStatChip(
//                 icon: Icons.schedule_rounded,
//                 label: 'Since',
//                 value: '${vendor.establishedYear}',
//                 isMobile: isMobile,
//               ),
//             ],
//           ),
//           if (vendor.categories.isNotEmpty) ...[
//             const SizedBox(height: 16),
//             Wrap(
//               spacing: 8,
//               runSpacing: 8,
//               children: vendor.categories.take(4).map((category) {
//                 return Container(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: isMobile ? 10 : 12,
//                     vertical: isMobile ? 6 : 8,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.15),
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(
//                       color: Colors.white.withOpacity(0.3),
//                       width: 1,
//                     ),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(
//                         Icons.category_rounded,
//                         size: isMobile ? 12 : 14,
//                 color: Colors.white,
//                       ),
//                       const SizedBox(width: 6),
//                       Text(
//                         category,
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontWeight: FontWeight.w600,
//                           fontSize: isMobile ? 11 : 12,
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               }).toList(),
//             ),
//           ],
//           const SizedBox(height: 16),
//           ...rows.map((row) {
//             return Padding(
//               padding: const EdgeInsets.only(bottom: 8),
//               child: Row(
//                 children: [
//                   Icon(
//                     row.icon,
//                     color: Colors.white70,
//                     size: isMobile ? 16 : 18,
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           row.label,
//                           style: TextStyle(
//                             color: Colors.white70,
//                             fontSize: isMobile ? 11 : 12,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                         const SizedBox(height: 2),
//                         GestureDetector(
//                           onTap: row.action,
//                 child: Text(
//                             row.value,
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: isMobile ? 12 : 13,
//                               fontWeight: FontWeight.w500,
//                             ),
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//             ],
//           ),
//                   ),
//                   if (row.action != null)
//                     Icon(
//                       Icons.arrow_outward_rounded,
//                       color: Colors.white70,
//                       size: isMobile ? 14 : 16,
//                     ),
//                 ],
//               ),
//             );
//           }),
//           const SizedBox(height: 12),
//           Wrap(
//             spacing: 10,
//             runSpacing: 10,
//             children: [
//               _HeroActionButton(
//                 icon: Icons.phone_rounded,
//                 label: 'Call Now',
//                 onPressed: () => onCall(vendor.phone),
//                 isPrimary: true,
//               ),
//               _HeroActionButton(
//                 icon: Icons.email_rounded,
//                 label: 'Email',
//                 onPressed: () => onMail(vendor.email),
//               ),
//               if (vendor.website.isNotEmpty)
//                 _HeroActionButton(
//                   icon: Icons.language_rounded,
//                   label: 'Website',
//                   onPressed: () => _launchWebsite(vendor.website),
//                 ),
//               _HeroActionButton(
//                 icon: Icons.share_rounded,
//                 label: 'Share',
//                 onPressed: () => _showShareSheet(context, vendor),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   void _showShareSheet(BuildContext context, VendorDetailModel vendor) {
//     final slug = _createSlug(vendor.name);
//     final moduleId = widget.moduleId ?? 1; // << correct source

//     final url =
//         "https://getondial.com/#/vendor/${vendor.id}?moduleId=$moduleId&slug=$slug";

//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
//       ),
//       builder: (context) {
//         return Padding(
//           padding: const EdgeInsets.all(24.0),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 "Share Vendor Link",
//                 style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//                   fontWeight: FontWeight.w800,
//                 ),
//               ),
//               const SizedBox(height: 20),
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(14),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.grey[300]!, width: 1.5),
//                   color: Colors.grey[50],
//                 ),
//                 child: Text(
//                   url,
//                   style: const TextStyle(fontSize: 13, fontFamily: 'monospace'),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               Row(
//                 children: [
//                   Expanded(
//                     child: ElevatedButton.icon(
//                       onPressed: () {
//                         Clipboard.setData(ClipboardData(text: url));
//                         Navigator.pop(context);
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(
//                             content: Text("URL copied to clipboard!"),
//                             duration: Duration(seconds: 2),
//                           ),
//                         );
//                       },
//                       icon: const Icon(Icons.copy_rounded, size: 18),
//                       label: const Text("Copy URL"),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: PremiumTheme.primaryRed,
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(vertical: 12),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: OutlinedButton.icon(
//                       onPressed: () => _shareWhatsApp(vendor),

//                       icon: const Icon(Icons.phone_rounded, size: 18),
//                       label: const Text("WhatsApp"),
//                       style: OutlinedButton.styleFrom(
//                         foregroundColor: Colors.green,
//                         side: const BorderSide(color: Colors.green, width: 1.5),
//                         padding: const EdgeInsets.symmetric(vertical: 12),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   // Future<void> _shareWhatsApp(String url, String storeName) async {
//   //   final message = "Check out $storeName on GetOnDial:\n$url";

//   //   final whatsappMobile = Uri.parse("whatsapp://send?text=$message");
//   //   final whatsappWeb = Uri.parse(
//   //     "https://wa.me/?text=${Uri.encodeComponent(message)}",
//   //   );

//   //   if (await canLaunchUrl(whatsappMobile)) {
//   //     await launchUrl(whatsappMobile, mode: LaunchMode.externalApplication);
//   //   } else {
//   //     await launchUrl(whatsappWeb, mode: LaunchMode.externalApplication);
//   //   }
//   // }
//   Future<void> _shareWhatsApp(VendorDetailModel vendor) async {
//     final slug = _createSlug(vendor.name);
//     final moduleId = widget.moduleId ?? 1;

//     final url =
//         "https://getondial.com/#/vendor/${vendor.id}?moduleId=$moduleId&slug=$slug";

//     final message = "Check out ${vendor.name} on GetOnDial:\n$url";

//     final whatsappMobile = Uri.parse(
//       "whatsapp://send?text=${Uri.encodeComponent(message)}",
//     );
//     final whatsappWeb = Uri.parse(
//       "https://wa.me/?text=${Uri.encodeComponent(message)}",
//     );

//     if (await canLaunchUrl(whatsappMobile)) {
//       await launchUrl(whatsappMobile, mode: LaunchMode.externalApplication);
//     } else {
//       await launchUrl(whatsappWeb, mode: LaunchMode.externalApplication);
//     }
//   }

//   Widget _buildGalleryStrip(BuildContext context, VendorDetailModel vendor) {
//     final images = vendor.gallery.take(4).toList();
//     if (images.isEmpty) return const SizedBox.shrink();

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Gallery & Coverage',
//           style: Theme.of(context).textTheme.headlineMedium?.copyWith(
//             fontWeight: FontWeight.w800,
//             fontSize: 20,
//           ),
//         ),
//         const SizedBox(height: 16),
//         SizedBox(
//           height: 160,
//           child: ListView.separated(
//             scrollDirection: Axis.horizontal,
//             itemCount: images.length,
//             separatorBuilder: (_, __) => const SizedBox(width: 16),
//             itemBuilder: (context, index) {
//               return _GalleryImageCard(imageUrl: images[index]);
//             },
//           ),
//         ),
//       ],
//     );
//   }


//   Widget _buildHighlightsSection(VendorDetailModel vendor, bool isMobile) {
//     final amenities = vendor.amenities.take(6).toList();
//     if (amenities.isEmpty) {
//       return const SizedBox.shrink();
//     }

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//           Text(
//             'Amenities',
//             style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//                 fontWeight: FontWeight.w900,
//                 fontSize: 22,
//                 letterSpacing: -0.5,
//                 color: Colors.grey[900],
//             ),
//           ),
//           const SizedBox(height: 16),
//           Wrap(
//             spacing: 12,
//             runSpacing: 12,
//           children: amenities
//                     .map(
//                       (a) => _HighlightChip(
//                         label: a,
//                         icon: Icons.check_circle_rounded,
//                       ),
//                     )
//                     .toList(),
//           ),
//       ],
//     );
//   }

//   Future<void> _launchPhone(String phone) async {
//     final sanitized = phone.replaceAll(RegExp(r'[^0-9+]'), '');
//     final uri = Uri(
//       scheme: 'tel',
//       path: sanitized.isNotEmpty ? sanitized : phone,
//     );
//     await _launchUri(uri);
//   }

//   Future<void> _launchEmail(String email) async {
//     final uri = Uri(scheme: 'mailto', path: email);
//     await _launchUri(uri);
//   }

//   Future<void> _launchWebsite(String url) async {
//     final normalized = url.startsWith('http') ? url : 'https://$url';
//     await _launchUri(Uri.parse(normalized));
//   }

//   Future<void> _launchUri(Uri uri) async {
//     if (await canLaunchUrl(uri)) {
//       await launchUrl(uri);
//     }
//   }

//   Widget _buildTabBar() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.grey[50],
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.grey[200]!, width: 1.5),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: TabBar(
//         controller: _tabController,
//         labelColor: PremiumTheme.primaryRed,
//         unselectedLabelColor: Colors.grey[600],
//         indicatorColor: PremiumTheme.primaryRed,
//         indicatorWeight: 3,
//         indicatorSize: TabBarIndicatorSize.label,
//         labelStyle: const TextStyle(
//           fontWeight: FontWeight.w700,
//           fontSize: 15,
//         ),
//         unselectedLabelStyle: const TextStyle(
//           fontWeight: FontWeight.w600,
//           fontSize: 15,
//         ),
//         tabs: const [
//           Tab(text: 'Products'),
//           Tab(text: 'About'),
//           Tab(text: 'Reviews'),
//         ],
//       ),
//     );
//   }

//   Widget _buildProductsTabSection(VendorDetailModel vendor, bool isMobile) {
//     final moduleId = widget.moduleId;
//     final padding = EdgeInsets.symmetric(horizontal: isMobile ? 8 : 0);

//     final itemsAsync =
//         (_itemsMode == 'recommended')
//             ? ref.watch(
//               storeItemsRecommendedProvider(
//                 StoreItemsArgs(
//                   storeId: vendor.id,
//                   offset: 1,
//                   limit: 30,
//                   moduleId: moduleId,
//                 ),
//               ),
//             )
//             : ref.watch(
//               storeItemsByCategoryProvider(
//                 StoreItemsArgs(
//                   storeId: vendor.id,
//                   categoryId: 0,
//                   offset: 1,
//                   limit: 30,
//                   type: 'all',
//                   moduleId: moduleId,
//                 ),
//               ),
//             );

//     return SingleChildScrollView(
//       child: Padding(
//         padding: const EdgeInsets.only(top: 8),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               child: Row(
//                 children: [
//                   ToggleButtons(
//                     isSelected: [
//                       _itemsMode == 'latest',
//                       _itemsMode == 'recommended',
//                     ],
//                     onPressed: (i) {
//                       setState(
//                         () => _itemsMode = (i == 0) ? 'latest' : 'recommended',
//                       );
//                     },
//                     borderRadius: BorderRadius.circular(10),
//                     selectedColor: Colors.white,
//                     fillColor: PremiumTheme.primaryRed,
//                     borderColor: Colors.grey[300]!,
//                     children: const [
//                       Padding(
//                         padding: EdgeInsets.symmetric(horizontal: 14),
//                         child: Text(
//                           'Latest',
//                           style: TextStyle(fontWeight: FontWeight.w600),
//                         ),
//                       ),
//                       Padding(
//                         padding: EdgeInsets.symmetric(horizontal: 14),
//                         child: Text(
//                           'Recommended',
//                           style: TextStyle(fontWeight: FontWeight.w600),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(width: 16),
//                   Expanded(
//                     child: Container(
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(16),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.04),
//                             blurRadius: 10,
//                             offset: const Offset(0, 2),
//                           ),
//                         ],
//                       ),
//                     child: TextField(
//                       controller: _searchCtrl,
//                       decoration: InputDecoration(
//                           hintText: 'Search products...',
//                           hintStyle: TextStyle(color: Colors.grey[500]),
//                           prefixIcon: Icon(
//                             Icons.search_rounded,
//                             color: Colors.grey[600],
//                           ),
//                           filled: true,
//                           fillColor: Colors.white,
//                         border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(16),
//                             borderSide: BorderSide(
//                               color: Colors.grey[200]!,
//                               width: 1.5,
//                             ),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(16),
//                           borderSide: BorderSide(
//                               color: Colors.grey[200]!,
//                             width: 1.5,
//                           ),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(16),
//                           borderSide: const BorderSide(
//                             color: PremiumTheme.primaryRed,
//                               width: 2.5,
//                           ),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(
//                             horizontal: 18,
//                             vertical: 16,
//                         ),
//                       ),
//                       onChanged: (_) => setState(() {}),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Padding(
//               padding: padding,
//               child: itemsAsync.when(
//                 data: (items) {
//                   List<ProductModel> list =
//                       items.isNotEmpty ? items : vendor.products;
//                   final q = _searchCtrl.text.trim().toLowerCase();
//                   if (q.isNotEmpty) {
//                     list =
//                         list
//                             .where(
//                               (p) =>
//                                   p.name.toLowerCase().contains(q) ||
//                                   p.description.toLowerCase().contains(q),
//                             )
//                             .toList();
//                   }
//                   if (list.isEmpty) {
//                     return Padding(
//                       padding: const EdgeInsets.symmetric(vertical: 80),
//                       child: Center(
//                         child: Column(
//                           children: [
//                             Container(
//                               padding: const EdgeInsets.all(24),
//                               decoration: BoxDecoration(
//                                 color: Colors.grey[100],
//                                 shape: BoxShape.circle,
//                               ),
//                               child: Icon(
//                               Icons.search_off_rounded,
//                               size: 64,
//                                 color: Colors.grey[500],
//                             ),
//                             ),
//                             const SizedBox(height: 24),
//                             Text(
//                               'No products found',
//                               style: Theme.of(context).textTheme.titleLarge?.copyWith(
//                                 color: Colors.grey[800],
//                                 fontWeight: FontWeight.w700,
//                                 fontSize: 20,
//                               ),
//                             ),
//                             const SizedBox(height: 8),
//                             Text(
//                               'Try adjusting your search',
//                               style: TextStyle(
//                                 color: Colors.grey[600],
//                                 fontSize: 14,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   }
//                   return LayoutBuilder(
//                     builder: (context, constraints) {
//                       final maxWidth = constraints.maxWidth;
//                       final columns = _calculateProductColumns(maxWidth);
//                       final ratio = _calculateProductAspectRatio(
//                         maxWidth,
//                         columns,
//                       );
//                       return GridView.builder(
//                         shrinkWrap: true,
//                         physics: const NeverScrollableScrollPhysics(),
//                         padding: EdgeInsets.only(top: isMobile ? 8 : 16),
//                         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                           crossAxisCount: columns,
//                           crossAxisSpacing: isMobile ? 10 : 16,
//                           mainAxisSpacing: isMobile ? 10 : 16,
//                           childAspectRatio: ratio,
//                         ),
//                         itemCount: list.length,
//                         itemBuilder: (context, index) {
//                           return _buildProductCard(list[index]);
//                         },
//                       );
//                     },
//                   );
//                 },
//                 loading:
//                     () => const Padding(
//                       padding: EdgeInsets.all(32),
//                       child: Center(
//                         child: CircularProgressIndicator(
//                           strokeWidth: 3,
//                           valueColor: AlwaysStoppedAnimation<Color>(
//                             PremiumTheme.primaryRed,
//                           ),
//                         ),
//                       ),
//                     ),
//                 error:
//                     (e, _) => Padding(
//                       padding: const EdgeInsets.all(16),
//                       child: Text('Items error: $e'),
//                     ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   int _calculateProductColumns(double width) {
//     if (width >= 1400) return 4;
//     if (width >= 1024) return 3;
//     if (width >= 720) return 2;
//     return 1;
//   }

//   double _calculateProductAspectRatio(double width, int columns) {
//     if (columns <= 0) return 0.65;
//     final totalSpacing = (columns - 1) * 16;
//     final itemWidth = (width - totalSpacing) / columns;
//     // Slightly tighter, more compact cards
//     if (itemWidth >= 400) return 0.78;
//     if (itemWidth >= 300) return 0.85;
//     if (itemWidth >= 200) return 0.9;
//     return 0.95;
//   }

//   Widget _buildProductCard(ProductModel product) {
//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(20),
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             Colors.white,
//             Colors.grey[50]!,
//           ],
//         ),
//         border: Border.all(
//           color: Colors.grey[200]!,
//           width: 1.5,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 20,
//             offset: const Offset(0, 6),
//             spreadRadius: -2,
//           ),
//           BoxShadow(
//             color: PremiumTheme.primaryRed.withOpacity(0.05),
//             blurRadius: 15,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       clipBehavior: Clip.antiAlias,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Product Image
//           AspectRatio(aspectRatio: 16 / 9, child: _productImage(product)),
//           // Product Info
//           _productInfo(product),
//         ],
//       ),
//     );
//   }

//   Widget _productImage(ProductModel product) {
//     return Stack(
//       fit: StackFit.expand,
//       children: [
//         CachedNetworkImage(
//           imageUrl: product.imageUrl,
//           fit: BoxFit.cover,
//           placeholder:
//               (_, __) => Container(
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [
//                       Colors.grey[200]!,
//                       Colors.grey[100]!,
//                     ],
//                   ),
//                 ),
//                 child: Icon(
//                   Icons.image_rounded,
//                   size: 48,
//                   color: Colors.grey[400],
//                 ),
//               ),
//           errorWidget:
//               (_, __, ___) => Container(
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [
//                       Colors.grey[200]!,
//                       Colors.grey[100]!,
//                     ],
//                   ),
//                 ),
//                 child: Icon(
//                   Icons.image_rounded,
//                   size: 48,
//                   color: Colors.grey[400],
//                 ),
//               ),
//         ),
//         // Subtle gradient overlay at bottom
//         Positioned(
//           bottom: 0,
//           left: 0,
//           right: 0,
//           child: Container(
//             height: 40,
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//                 colors: [
//                   Colors.transparent,
//                   Colors.black.withOpacity(0.1),
//                 ],
//               ),
//                 ),
//               ),
//         ),
//       ],
//     );
//   }

//   Widget _productInfo(ProductModel product) {
//     final description = product.description.trim();
//     final isMobile = MediaQuery.of(context).size.width < 600;
//     return Padding(
//       padding: EdgeInsets.all(isMobile ? 8 : 10),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Category Tag
//           if (product.category.isNotEmpty) ...[
//             Container(
//               padding: EdgeInsets.symmetric(
//                 horizontal: isMobile ? 8 : 10,
//                 vertical: isMobile ? 4 : 5,
//               ),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [
//                     PremiumTheme.primaryRed.withOpacity(0.15),
//                     PremiumTheme.primaryRed.withOpacity(0.08),
//                   ],
//                 ),
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(
//                   color: PremiumTheme.primaryRed.withOpacity(0.2),
//                   width: 1,
//                 ),
//               ),
//               child: Text(
//                 product.category,
//                 style: TextStyle(
//                   fontSize: isMobile ? 10 : 11,
//                   fontWeight: FontWeight.w700,
//                   color: PremiumTheme.primaryRed,
//                 ),
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//             SizedBox(height: isMobile ? 6 : 8),
//           ],
//           // Product Name
//           Text(
//             product.name,
//             style: TextStyle(
//               fontSize: isMobile ? 15 : 16,
//               fontWeight: FontWeight.w800,
//               height: 1.2,
//               color: Colors.grey[900],
//             ),
//             maxLines: 2,
//             overflow: TextOverflow.ellipsis,
//           ),
//           SizedBox(height: isMobile ? 6 : 8),
//           // Rating
//           Container(
//             padding: EdgeInsets.symmetric(
//               horizontal: isMobile ? 6 : 8,
//               vertical: isMobile ? 3 : 4,
//             ),
//             decoration: BoxDecoration(
//               color: Colors.amber.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(
//                 Icons.star_rounded,
//                   color: Colors.amber[700],
//                   size: isMobile ? 14 : 16,
//               ),
//                 SizedBox(width: 4),
//               Text(
//                 product.rating.toStringAsFixed(1),
//                 style: TextStyle(
//                     fontSize: isMobile ? 12 : 13,
//                     fontWeight: FontWeight.w700,
//                     color: Colors.grey[800],
//                 ),
//               ),
//             ],
//             ),
//           ),
//           if (description.isNotEmpty) ...[
//             SizedBox(height: isMobile ? 4 : 6),
//             Flexible(
//               child: Text(
//                 description,
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//                 style: TextStyle(
//                   color: Colors.grey[600],
//                   fontSize: isMobile ? 10 : 12,
//                   height: 1.2,
//                 ),
//               ),
//             ),
//           ],
//           SizedBox(height: isMobile ? 4 : 6),
//           // Price and Action
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               Text(
//                 '₹${product.price.toStringAsFixed(0)}',
//                 style: TextStyle(
//                   fontSize: isMobile ? 16 : 18,
//                   fontWeight: FontWeight.w800,
//                   color: PremiumTheme.primaryRed,
//                 ),
//               ),
//               if (product.inStock)
//                 Container(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: isMobile ? 8 : 12,
//                     vertical: isMobile ? 4 : 6,
//                   ),
//                   decoration: BoxDecoration(
//                     color: PremiumTheme.primaryRed,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Icon(
//                     Icons.shopping_cart_outlined,
//                     color: Colors.white,
//                     size: isMobile ? 16 : 18,
//                   ),
//                 )
//               else
//                 Container(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: isMobile ? 8 : 12,
//                     vertical: isMobile ? 4 : 6,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.grey[300],
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Icon(
//                     Icons.lock_outline,
//                     color: Colors.grey[600],
//                     size: isMobile ? 16 : 18,
//                   ),
//                 ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildAboutTab(VendorDetailModel vendor, bool isMobile) {
//     final horizontal =
//         ResponsiveBreakpoints.getHorizontalPadding(context);
//     return SingleChildScrollView(
//       padding: EdgeInsets.fromLTRB(
//         horizontal,
//         24,
//         horizontal,
//         24,
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Business hours as chips inside a card
//           Text(
//             'Business Hours',
//             style: Theme.of(context).textTheme.headlineMedium?.copyWith(
//                   fontWeight: FontWeight.w900,
//                   fontSize: 22,
//                   letterSpacing: -0.5,
//                   color: Colors.grey[900],
//             ),
//           ),
//           const SizedBox(height: 16),
//           Container(
//             width: double.infinity,
//             padding: EdgeInsets.all(isMobile ? 18 : 24),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//                 colors: [
//                   Colors.white,
//                   Colors.grey[50]!,
//                 ],
//               ),
//               borderRadius: BorderRadius.circular(24),
//               border: Border.all(
//                 color: Colors.grey[200]!,
//                 width: 1.5,
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.06),
//                   blurRadius: 20,
//                   offset: const Offset(0, 4),
//                   spreadRadius: -2,
//                 ),
//                 BoxShadow(
//                   color: PremiumTheme.primaryRed.withOpacity(0.04),
//                   blurRadius: 15,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: Wrap(
//               spacing: 12,
//               runSpacing: 12,
//               children: vendor.businessHours.entries.map((entry) {
//                 return _ProfileStatChip(
//                   icon: Icons.access_time_rounded,
//                   label: entry.key,
//                   value: entry.value,
//                     );
//                   }).toList(),
//             ),
//           ),
//           const SizedBox(height: 28),

//           // Amenities
//           if (vendor.amenities.isNotEmpty) ...[
//           Text(
//             'Amenities & Services',
//               style:
//                   Theme.of(context).textTheme.headlineMedium?.copyWith(
//                         fontWeight: FontWeight.w900,
//                         fontSize: 22,
//                         letterSpacing: -0.5,
//                         color: Colors.grey[900],
//                       ),
//             ),
//             const SizedBox(height: 14),
//           Wrap(
//             spacing: 12,
//             runSpacing: 12,
//               children: vendor.amenities
//                   .map(
//                     (amenity) => _HighlightChip(
//                     label: amenity,
//                     icon: Icons.check_circle_rounded,
//                     ),
//                   )
//                   .toList(),
//             ),
//             const SizedBox(height: 28),
//           ],

//           // Contact card (same visual language as Business profile)
//           Text(
//             'Contact',
//             style: Theme.of(context).textTheme.headlineMedium?.copyWith(
//                   fontWeight: FontWeight.w900,
//                   fontSize: 22,
//                   letterSpacing: -0.5,
//                   color: Colors.grey[900],
//                 ),
//           ),
//           const SizedBox(height: 14),
//           Container(
//             width: double.infinity,
//             padding: EdgeInsets.all(isMobile ? 18 : 24),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//                 colors: [
//                   Colors.white,
//                   Colors.grey[50]!,
//                 ],
//               ),
//               borderRadius: BorderRadius.circular(24),
//               border: Border.all(
//                 color: Colors.grey[200]!,
//                 width: 1.5,
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.06),
//                   blurRadius: 20,
//                   offset: const Offset(0, 4),
//                   spreadRadius: -2,
//                 ),
//                 BoxShadow(
//                   color: PremiumTheme.primaryRed.withOpacity(0.04),
//                   blurRadius: 15,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//                 _ContactRow(
//                   icon: Icons.phone_rounded,
//                   label: 'Phone',
//                   value: vendor.phone,
//                   onTap: () => _launchPhone(vendor.phone),
//                 ),
//                 const Divider(height: 20, thickness: 1),
//                 _ContactRow(
//                   icon: Icons.email_rounded,
//                   label: 'Email',
//                   value: vendor.email,
//                   onTap: () => _launchEmail(vendor.email),
//                 ),
//                 const Divider(height: 20, thickness: 1),
//                 if (vendor.website.isNotEmpty) ...[
//                   _ContactRow(
//                     icon: Icons.language_rounded,
//                     label: 'Website',
//                     value: vendor.website,
//                     onTap: () => _launchWebsite(vendor.website),
//                   ),
//                   const Divider(height: 20, thickness: 1),
//                 ],
//                 _ContactRow(
//                   icon: Icons.location_on_rounded,
//                   label: 'Address',
//                   value: vendor.address,
//                   onTap: null,
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 32),
//         ],
//       ),
//     );
//   }

//   Widget _buildReviewsTab(List<ReviewModel> reviews, bool isMobile) {
//     if (kDebugMode) {
//       print('[VendorDetailPage] Reviews tab: ${reviews.length} reviews');
//     }
//     if (reviews.isEmpty) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(vertical: 80),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(24),
//                 decoration: BoxDecoration(
//                   color: Colors.grey[100],
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(
//                 Icons.rate_review_rounded,
//                 size: 64,
//                   color: Colors.grey[500],
//               ),
//               ),
//               const SizedBox(height: 24),
//               Text(
//                 'No reviews yet',
//                 style: Theme.of(context).textTheme.titleLarge?.copyWith(
//                   color: Colors.grey[800],
//                   fontWeight: FontWeight.w700,
//                   fontSize: 20,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 'Be the first to review this store',
//                 style: TextStyle(
//                   color: Colors.grey[600],
//                   fontSize: 14,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     final horizontal = ResponsiveBreakpoints.getHorizontalPadding(context);
//     return ListView.builder(
//       padding: EdgeInsets.fromLTRB(horizontal, 24, horizontal, 24),
//       itemCount: reviews.length,
//       itemBuilder: (context, index) {
//         final review = reviews[index];
//         return Container(
//           margin: const EdgeInsets.only(bottom: 20),
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//               colors: [
//                 Colors.white,
//                 Colors.grey[50]!,
//               ],
//             ),
//             borderRadius: BorderRadius.circular(24),
//             border: Border.all(
//               color: Colors.grey[200]!,
//               width: 1.5,
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.06),
//                 blurRadius: 20,
//                 offset: const Offset(0, 4),
//                 spreadRadius: -2,
//               ),
//               BoxShadow(
//                 color: PremiumTheme.primaryRed.withOpacity(0.03),
//                 blurRadius: 15,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           padding: const EdgeInsets.all(22),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Container(
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       border: Border.all(
//                         color: PremiumTheme.primaryRed.withOpacity(0.2),
//                         width: 2,
//                       ),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.05),
//                           blurRadius: 8,
//                           offset: const Offset(0, 2),
//                         ),
//                       ],
//                     ),
//                     child: NetworkCircleAvatar(
//                     imageUrl: review.avatar ?? '',
//                       radius: 32,
//                       backgroundColor: Colors.grey[100]!,
//                       fallback: Icon(
//                         Icons.person_rounded,
//                         size: 32,
//                         color: Colors.grey[600],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 16),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           children: [
//                             Expanded(
//                               child: Text(
//                           review.customerName,
//                                 style: TextStyle(
//                                   fontWeight: FontWeight.w800,
//                                   fontSize: 16,
//                                   color: Colors.grey[900],
//                                 ),
//                               ),
//                             ),
//                             Container(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 8,
//                                 vertical: 4,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: Colors.grey[100],
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                               child: Text(
//                                 _formatDate(review.date),
//                                 style: TextStyle(
//                                   fontSize: 11,
//                                   color: Colors.grey[600],
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 8),
//                         Row(
//                           children: List.generate(5, (i) {
//                             return Container(
//                               margin: const EdgeInsets.only(right: 2),
//                               child: Icon(
//                                 i < review.rating.round()
//                                   ? Icons.star_rounded
//                                   : Icons.star_border_rounded,
//                                 size: 18,
//                                 color: Colors.amber[700],
//                               ),
//                             );
//                           }),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               Container(
//                 padding: const EdgeInsets.all(14),
//                 decoration: BoxDecoration(
//                   color: Colors.grey[50],
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(
//                     color: Colors.grey[200]!,
//                     width: 1,
//                   ),
//                 ),
//                 child: Text(
//                 review.comment,
//                 style: TextStyle(
//                     color: Colors.grey[800],
//                     height: 1.6,
//                   fontSize: 14,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   String _formatDate(DateTime date) {
//     final diff = DateTime.now().difference(date).inDays;
//     if (diff == 0) return 'Today';
//     if (diff == 1) return 'Yesterday';
//     if (diff < 7) return '$diff days ago';
//     if (diff < 30) return '${(diff / 7).floor()} weeks ago';
//     return '${(diff / 30).floor()} months ago';
//   }
// }

// // ==================== CUSTOM WIDGETS ==================== //

// class _GalleryImageCard extends StatefulWidget {
//   final String imageUrl;

//   const _GalleryImageCard({required this.imageUrl});

//   @override
//   State<_GalleryImageCard> createState() => _GalleryImageCardState();
// }

// class _GalleryImageCardState extends State<_GalleryImageCard> {
//   bool isHovered = false;

//   @override
//   Widget build(BuildContext context) {
//     return MouseRegion(
//       onEnter: (_) => setState(() => isHovered = true),
//       onExit: (_) => setState(() => isHovered = false),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 300),
//         curve: Curves.easeOut,
//         transform: Matrix4.identity()..translate(0, isHovered ? -6 : 0),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(isHovered ? 0.2 : 0.1),
//               blurRadius: isHovered ? 20 : 10,
//               offset: Offset(0, isHovered ? 8 : 2),
//             ),
//           ],
//         ),
//         child: AspectRatio(
//           aspectRatio: 1.4,
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(16),
//             child: CachedNetworkImage(
//               imageUrl: widget.imageUrl,
//               fit: BoxFit.cover,
//               placeholder: (_, __) => Container(color: Colors.grey[300]),
//               errorWidget:
//                   (_, __, ___) => Container(
//                     color: Colors.grey[300],
//                     child: Icon(
//                       Icons.image_rounded,
//                       size: 48,
//                       color: Colors.grey[600],
//                     ),
//                   ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _HeroActionButton extends StatefulWidget {
//   final IconData icon;
//   final String label;
//   final VoidCallback onPressed;
//   final bool isPrimary;

//   const _HeroActionButton({
//     required this.icon,
//     required this.label,
//     required this.onPressed,
//     this.isPrimary = false,
//   });

//   @override
//   State<_HeroActionButton> createState() => _HeroActionButtonState();
// }

// class _HeroActionButtonState extends State<_HeroActionButton> {
//   bool isHovered = false;

//   @override
//   Widget build(BuildContext context) {
//     return MouseRegion(
//       onEnter: (_) => setState(() => isHovered = true),
//       onExit: (_) => setState(() => isHovered = false),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         decoration: BoxDecoration(
//           color:
//               widget.isPrimary
//                   ? PremiumTheme.primaryRed
//                   : Colors.white.withOpacity(isHovered ? 0.15 : 0.1),
//           borderRadius: BorderRadius.circular(10),
//           border:
//               widget.isPrimary
//                   ? null
//                   : Border.all(
//                     color: Colors.white.withOpacity(isHovered ? 0.4 : 0.2),
//                     width: 1.5,
//                   ),
//         ),
//         child: Material(
//           color: Colors.transparent,
//           child: InkWell(
//             onTap: widget.onPressed,
//             borderRadius: BorderRadius.circular(10),
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(widget.icon, size: 18, color: Colors.white),
//                   const SizedBox(width: 6),
//                   Text(
//                     widget.label,
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.w600,
//                       fontSize: 13,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _HighlightChip extends StatefulWidget {
//   final String label;
//   final IconData icon;

//   const _HighlightChip({required this.label, required this.icon});

//   @override
//   State<_HighlightChip> createState() => _HighlightChipState();
// }

// class _HighlightChipState extends State<_HighlightChip> {
//   bool isHovered = false;

//   @override
//   Widget build(BuildContext context) {
//     return MouseRegion(
//       onEnter: (_) => setState(() => isHovered = true),
//       onExit: (_) => setState(() => isHovered = false),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         transform: Matrix4.identity()..scale(isHovered ? 1.05 : 1.0),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               PremiumTheme.primaryRed.withOpacity(0.12),
//               PremiumTheme.primaryRed.withOpacity(0.05),
//             ],
//           ),
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(
//             color: PremiumTheme.primaryRed.withOpacity(isHovered ? 0.4 : 0.2),
//             width: 1.5,
//           ),
//         ),
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(widget.icon, size: 16, color: PremiumTheme.primaryRed),
//             const SizedBox(width: 6),
//             Text(
//               widget.label,
//               style: const TextStyle(
//                 color: PremiumTheme.primaryRed,
//                 fontWeight: FontWeight.w600,
//                 fontSize: 13,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _ProfileStatChip extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final String value;

//   const _ProfileStatChip({
//     required this.icon,
//     required this.label,
//     required this.value,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final isMobile = MediaQuery.of(context).size.width < 600;
//     return Container(
//       padding: EdgeInsets.symmetric(
//         horizontal: isMobile ? 10 : 12,
//         vertical: isMobile ? 6 : 8,
//       ),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             Colors.white,
//             Colors.grey[50]!,
//           ],
//         ),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: PremiumTheme.primaryRed.withOpacity(0.2),
//           width: 1.5,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//           BoxShadow(
//             color: PremiumTheme.primaryRed.withOpacity(0.05),
//             blurRadius: 6,
//             offset: const Offset(0, 1),
//           ),
//         ],
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(
//             icon,
//             size: isMobile ? 15 : 17,
//             color: PremiumTheme.primaryRed,
//           ),
//           const SizedBox(width: 6),
//           Text(
//             value,
//             style: TextStyle(
//               fontWeight: FontWeight.w700,
//               fontSize: isMobile ? 12 : 13,
//             ),
//           ),
//           const SizedBox(width: 4),
//           Text(
//             label,
//             style: TextStyle(
//               color: Colors.grey[600],
//               fontSize: isMobile ? 11 : 12,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _HeroStatChip extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final String value;
//   final bool isMobile;

//   const _HeroStatChip({
//     required this.icon,
//     required this.label,
//     required this.value,
//     required this.isMobile,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.symmetric(
//         horizontal: isMobile ? 10 : 12,
//         vertical: isMobile ? 6 : 8,
//       ),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.15),
//         borderRadius: BorderRadius.circular(999),
//         border: Border.all(
//           color: Colors.white.withOpacity(0.3),
//           width: 1.2,
//         ),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(
//             icon,
//             size: isMobile ? 14 : 16,
//             color: Colors.white,
//           ),
//           const SizedBox(width: 6),
//           Text(
//             value,
//             style: TextStyle(
//               color: Colors.white,
//               fontWeight: FontWeight.w700,
//               fontSize: isMobile ? 12 : 13,
//             ),
//           ),
//           const SizedBox(width: 4),
//           Text(
//             label,
//             style: TextStyle(
//               color: Colors.white70,
//               fontSize: isMobile ? 11 : 12,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _ContactRow extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final String value;
//   final VoidCallback? onTap;

//   const _ContactRow({
//     required this.icon,
//     required this.label,
//     required this.value,
//     this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final isMobile = MediaQuery.of(context).size.width < 600;
//     final textStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
//           fontSize: isMobile ? 13 : 14,
//         );
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(10),
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 6),
//         child: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: PremiumTheme.primaryRed.withOpacity(0.08),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Icon(
//                 icon,
//                 color: PremiumTheme.primaryRed,
//                 size: isMobile ? 18 : 20,
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     label,
//                     style: Theme.of(context).textTheme.labelMedium?.copyWith(
//                           fontWeight: FontWeight.w600,
//                           color: Colors.grey[700],
//                           fontSize: isMobile ? 11 : 12,
//                         ),
//                   ),
//                   const SizedBox(height: 2),
//                   Text(
//                     value,
//                     style: textStyle,
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ],
//               ),
//             ),
//             if (onTap != null)
//               Icon(
//                 Icons.arrow_outward_rounded,
//                 size: isMobile ? 16 : 18,
//                 color: PremiumTheme.primaryRed,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _BusinessInfoRow extends StatefulWidget {
//   final _BusinessRow row;
//   final VoidCallback? onAction;

//   const _BusinessInfoRow({required this.row, required this.onAction});

//   @override
//   State<_BusinessInfoRow> createState() => _BusinessInfoRowState();
// }

// class _BusinessInfoRowState extends State<_BusinessInfoRow> {
//   bool isHovered = false;

//   @override
//   Widget build(BuildContext context) {
//     return MouseRegion(
//       onEnter: (_) => setState(() => isHovered = true),
//       onExit: (_) => setState(() => isHovered = false),
//       child: ListTile(
//         contentPadding: EdgeInsets.zero,
//         leading: Container(
//           padding: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: PremiumTheme.primaryRed.withOpacity(0.1),
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Icon(
//             widget.row.icon,
//             color: PremiumTheme.primaryRed,
//             size: 20,
//           ),
//         ),
//         title: Text(
//           widget.row.label,
//           style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
//         ),
//         subtitle: Text(
//           widget.row.value,
//           style: TextStyle(color: Colors.grey[600], fontSize: 13),
//         ),
//         trailing:
//             widget.row.action != null
//                 ? AnimatedContainer(
//                   duration: const Duration(milliseconds: 200),
//                   decoration: BoxDecoration(
//                     color:
//                         isHovered
//                             ? PremiumTheme.primaryRed.withOpacity(0.1)
//                             : Colors.transparent,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: IconButton(
//                     icon: const Icon(Icons.arrow_outward_rounded, size: 20),
//                     color: PremiumTheme.primaryRed,
//                     onPressed: widget.row.action,
//                   ),
//                 )
//                 : null,
//       ),
//     );
//   }
// }

// class _BusinessRow {
//   final IconData icon;
//   final String label;
//   final String value;
//   final VoidCallback? action;

//   const _BusinessRow({
//     required this.icon,
//     required this.label,
//     required this.value,
//     this.action,
//   });
// }
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
// import 'package:share_plus/share_plus.dart';

import '../../core/responsive/responsive_breakpoints.dart';
import '../../core/theme/premium_theme.dart';
import '../../core/models/vendor_detail_model.dart';
import '../../core/models/review_model.dart';
import '../../core/providers/api_provider.dart';
import '../../core/util/global_keyboard_scroll_handler.dart';
import '../../core/models/product_model.dart';
import '../../shared/widgets/network_circle_avatar.dart';

class VendorDetailPage extends ConsumerStatefulWidget {
  final String vendorId;
  final int? moduleId;

  const VendorDetailPage({super.key, required this.vendorId, this.moduleId});

  @override
  ConsumerState<VendorDetailPage> createState() => _VendorDetailPageState();
}

class _VendorDetailPageState extends ConsumerState<VendorDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _itemsMode = 'latest';
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _keyboardFocusNode = FocusNode();
  static const double _scrollStep = 100.0;

  // For continuous scrolling when key is held down
  Timer? _scrollTimer;
  LogicalKeyboardKey? _pressedKey;
  static const Duration _initialScrollDelay = Duration(milliseconds: 300);
  static const Duration _continuousScrollInterval = Duration(milliseconds: 50);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _setupKeyboardNavigation();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Request focus after dependencies change (ensures widget tree is built)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _requestFocusWithRetry();
      }
    });
  }

  void _requestFocusWithRetry({int retries = 3}) {
    if (!mounted) return;

    // Try to request focus immediately
    if (_keyboardFocusNode.canRequestFocus) {
      _keyboardFocusNode.requestFocus();
    }

    // Retry if focus wasn't gained (common in production builds)
    if (retries > 0 && !_keyboardFocusNode.hasFocus) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          _requestFocusWithRetry(retries: retries - 1);
        }
      });
    }
  }

  @override
  void dispose() {
    _stopContinuousScroll();
    _tabController.dispose();
    _searchCtrl.dispose();
    _scrollController.dispose();
    _keyboardFocusNode.dispose();
    KeyboardController.onUp = null;
    KeyboardController.onDown = null;
    KeyboardController.onLeft = null;
    KeyboardController.onRight = null;
    super.dispose();
  }

  void _stopContinuousScroll() {
    _scrollTimer?.cancel();
    _scrollTimer = null;
    _pressedKey = null;
  }

  void _startContinuousScroll(LogicalKeyboardKey key, double scrollDelta) {
    // Stop any existing scroll
    _stopContinuousScroll();

    _pressedKey = key;

    // First scroll immediately
    _performScroll(scrollDelta);

    // Then start continuous scrolling after initial delay
    _scrollTimer = Timer(_initialScrollDelay, () {
      if (_pressedKey == key && mounted) {
        // Start repeating timer for continuous scroll
        _scrollTimer = Timer.periodic(_continuousScrollInterval, (timer) {
          if (_pressedKey != key || !mounted) {
            timer.cancel();
            _stopContinuousScroll();
            return;
          }
          _performScroll(scrollDelta);
        });
      }
    });
  }

  void _performScroll(double scrollDelta) {
    if (!mounted || !_scrollController.hasClients) return;

    if (!_scrollController.position.hasContentDimensions) return;

    final newOffset = (_scrollController.offset + scrollDelta).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );

    if (newOffset != _scrollController.offset) {
      _scrollController.jumpTo(
        newOffset,
      ); // Use jumpTo for continuous scrolling (smoother)
    } else {
      // Reached boundary, stop scrolling
      _stopContinuousScroll();
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
        _startContinuousScroll(LogicalKeyboardKey.arrowUp, -_scrollStep);
        // Also trigger immediate scroll via handler for backward compatibility
        KeyboardController.up();
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        _startContinuousScroll(LogicalKeyboardKey.arrowDown, _scrollStep);
        // Also trigger immediate scroll via handler for backward compatibility
        KeyboardController.down();
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
        _startContinuousScroll(LogicalKeyboardKey.arrowLeft, -_scrollStep);
        // Also trigger immediate scroll via handler for backward compatibility
        KeyboardController.left();
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
        _startContinuousScroll(LogicalKeyboardKey.arrowRight, _scrollStep);
        // Also trigger immediate scroll via handler for backward compatibility
        KeyboardController.right();
        return KeyEventResult.handled;
      }
    } else if (event is KeyUpEvent) {
      // Stop continuous scrolling when key is released
      if (event.logicalKey == LogicalKeyboardKey.arrowUp ||
          event.logicalKey == LogicalKeyboardKey.arrowDown ||
          event.logicalKey == LogicalKeyboardKey.arrowLeft ||
          event.logicalKey == LogicalKeyboardKey.arrowRight) {
        if (_pressedKey == event.logicalKey) {
          _stopContinuousScroll();
        }
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  void _setupKeyboardNavigation() {
    KeyboardController.onUp = () {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients &&
            _scrollController.position.hasContentDimensions) {
          final newOffset = (_scrollController.offset - _scrollStep).clamp(
            0.0,
            _scrollController.position.maxScrollExtent,
          );
          if (newOffset != _scrollController.offset) {
            _scrollController.animateTo(
              newOffset,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        }
      });
    };

    KeyboardController.onDown = () {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients &&
            _scrollController.position.hasContentDimensions) {
          final newOffset = (_scrollController.offset + _scrollStep).clamp(
            0.0,
            _scrollController.position.maxScrollExtent,
          );
          if (newOffset != _scrollController.offset) {
            _scrollController.animateTo(
              newOffset,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        }
      });
    };

    KeyboardController.onLeft = () {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients &&
            _scrollController.position.hasContentDimensions) {
          final newOffset = (_scrollController.offset - _scrollStep).clamp(
            0.0,
            _scrollController.position.maxScrollExtent,
          );
          if (newOffset != _scrollController.offset) {
            _scrollController.animateTo(
              newOffset,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        }
      });
    };

    KeyboardController.onRight = () {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients &&
            _scrollController.position.hasContentDimensions) {
          final newOffset = (_scrollController.offset + _scrollStep).clamp(
            0.0,
            _scrollController.position.maxScrollExtent,
          );
          if (newOffset != _scrollController.offset) {
            _scrollController.animateTo(
              newOffset,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        }
      });
    };
  }

  // Helper function to create slug from vendor name
  String _createSlug(String name) {
    return name
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s-]'), '') // Remove special characters
        .replaceAll(RegExp(r'\s+'), '-') // Replace spaces with hyphens
        .replaceAll(RegExp(r'-+'), '-') // Replace multiple hyphens with single
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final padding = ResponsiveBreakpoints.getHorizontalPadding(context);
    final isMobile = ResponsiveBreakpoints.isMobile(context);
    final isDesktop = ResponsiveBreakpoints.isDesktop(context);
    final double tabHeight =
        isMobile ? MediaQuery.of(context).size.height * 0.85 : 820.0;

    final detailAsync = ref.watch(
      vendorDetailProvider(
        VendorDetailArgs(id: widget.vendorId, moduleId: widget.moduleId),
      ),
    );

    return detailAsync.when(
      loading: () => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(
                  PremiumTheme.primaryRed,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Loading vendor details...',
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
      error: (e, stackTrace) => Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: PremiumTheme.darkBlack,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                const SizedBox(height: 16),
                Text(
                  'Error loading vendor details',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Please check your connection and try again.',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    // Refresh the provider
                    ref.invalidate(
                      vendorDetailProvider(
                        VendorDetailArgs(
                          id: widget.vendorId,
                          moduleId: widget.moduleId,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PremiumTheme.primaryRed,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (vendor) {
        if (vendor == null) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: PremiumTheme.darkBlack,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.storefront_rounded,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Vendor not found',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'The vendor details could not be loaded. This vendor may not exist or may have been removed.',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Go Back'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: PremiumTheme.primaryRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Use Focus widget with robust focus handling for production compatibility
        // GestureDetector ensures focus is captured on user interaction (critical for production)
        return Focus(
          focusNode: _keyboardFocusNode,
          autofocus: true,
          canRequestFocus: true,
          skipTraversal: false,
          onKeyEvent: _handleKeyEvent,
          child: GestureDetector(
            // Ensure focus is captured on any user interaction (click/tap)
            // This is critical in production where autofocus may be blocked by browsers
            onTap: () {
              if (!_keyboardFocusNode.hasFocus && mounted) {
                _keyboardFocusNode.requestFocus();
              }
            },
            behavior: HitTestBehavior.translucent,
            child: Scaffold(
              body: CustomScrollView(
                controller: _scrollController,
                slivers: [
                  _buildHeroHeader(vendor, isMobile),
                  SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: Column(
                          children: [
                            const SizedBox(height: 40),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: padding,
                              ),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth:
                                      isDesktop ? 1200 : double.infinity,
                                ),
                                child: _buildBodySections(
                                  context: context,
                                  vendor: vendor,
                                  isMobile: isMobile,
                                  tabHeight: tabHeight,
                                ),
                              ),
                            ),
                            const SizedBox(height: 80),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              floatingActionButton: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [
                      PremiumTheme.primaryRed,
                      PremiumTheme.primaryRed.withOpacity(0.9),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: PremiumTheme.primaryRed.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: FloatingActionButton.extended(
                  onPressed: () => _launchPhone(vendor.phone),
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  icon: const Icon(Icons.phone_rounded, size: 22),
                  label: Text(
                    'Call ${vendor.phone}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _coverImageForVendor(VendorDetailModel vendor) {
    // Use only the store logo as the hero image
    if (_hasValidImage(vendor.logoUrl)) {
      return vendor.logoUrl.trim();
    }
    // Fallback dummy image if logo is missing/invalid
    return 'https://dummyimage.com/1200x600/111827/ffffff&text=Store';
  }

  Widget _buildBodySections({
    required BuildContext context,
    required VendorDetailModel vendor,
    required bool isMobile,
    required double tabHeight,
  }) {
    final isWide = MediaQuery.of(context).size.width >= 960;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: _buildHighlightsSection(vendor, isMobile),
              ),
              const SizedBox(width: 32),
              Expanded(
                flex: 2,
                child: _buildGalleryStrip(context, vendor),
              ),
            ],
          )
        else ...[
          _buildGalleryStrip(context, vendor),
          const SizedBox(height: 24),
          _buildHighlightsSection(vendor, isMobile),
        ],
        const SizedBox(height: 40),
        _buildTabBar(),
        const SizedBox(height: 32),
        SizedBox(
          height: tabHeight,
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildProductsTabSection(vendor, isMobile),
              _buildAboutTab(vendor, isMobile),
              _buildReviewsTab(vendor.reviews, isMobile),
            ],
          ),
        ),
      ],
    );
  }

  bool _hasValidImage(String? url) {
    if (url == null) return false;
    final trimmed = url.trim();
    if (trimmed.isEmpty) return false;
    final lower = trimmed.toLowerCase();
    return lower != 'null' && lower != 'undefined';
  }

  /// UPDATED: Hero header with centered circular logo (no blur / no filter)
  Widget _buildHeroHeader(VendorDetailModel vendor, bool isMobile) {
    return SliverAppBar(
      expandedHeight: isMobile ? 650 : 750,
      pinned: true,
      stretch: true,
      backgroundColor: const Color(0xFF0A0E27),
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.fadeTitle, StretchMode.zoomBackground],
        background: LayoutBuilder(
          builder: (context, constraints) {
            final isMobileBg = constraints.maxWidth < 720;
            final logoUrl = _hasValidImage(vendor.logoUrl)
                ? vendor.logoUrl.trim()
                : 'https://dummyimage.com/400x400/ffffff/000000&text=Store';

            return Stack(
              fit: StackFit.expand,
              children: [
                // Modern gradient background with depth
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF0A0E27),
                        Color(0xFF1A1F3A),
                        Color(0xFF0F172A),
                      ],
                      stops: [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
                // Subtle radial gradient overlay for depth
                Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.topRight,
                      radius: 1.2,
                      colors: [
                        PremiumTheme.primaryRed.withOpacity(0.08),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),

                // Centered rectangular logo stretched horizontally
                Positioned(
                  top: isMobileBg ? 50 : 60,
                  left: isMobileBg ? 20 : 40,
                  right: isMobileBg ? 20 : 40,
                  child: Container(
                    height: isMobileBg ? 160 : 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                          spreadRadius: 2,
                        ),
                        BoxShadow(
                          color: PremiumTheme.primaryRed.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: CachedNetworkImage(
                        imageUrl: logoUrl,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                        placeholder: (_, __) => Container(
                          color: Colors.grey[800],
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white70,
                              ),
                            ),
                          ),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          color: Colors.grey[800],
                          child: Icon(
                            Icons.storefront_rounded,
                            size: isMobileBg ? 80 : 120,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Info panel positioned below logo with proper spacing
                Positioned(
                  left: 16,
                  right: 16,
                  top: isMobileBg ? 230 : 280, // Position below logo (50 + 160 + 20 spacing)
                  bottom: 20,
                  child: _buildHeroInfoPanel(
                    vendor: vendor,
                    isMobile: isMobile,
                    onCall: _launchPhone,
                    onMail: _launchEmail,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeroInfoPanel({
    required VendorDetailModel vendor,
    required bool isMobile,
    required void Function(String) onCall,
    required void Function(String) onMail,
  }) {
    final rows = <_BusinessRow>[
      _BusinessRow(
        icon: Icons.phone_rounded,
        label: 'Phone',
        value: vendor.phone,
        action: () => onCall(vendor.phone),
      ),
      _BusinessRow(
        icon: Icons.email_rounded,
        label: 'Email',
        value: vendor.email,
        action: () => onMail(vendor.email),
      ),
      if (vendor.website.isNotEmpty)
        _BusinessRow(
          icon: Icons.language_rounded,
          label: 'Website',
          value: vendor.website,
          action: () => _launchWebsite(vendor.website),
        ),
    ];

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.black.withOpacity(0.7),
            Colors.black.withOpacity(0.85),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.white.withOpacity(0.15),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 40,
            offset: const Offset(0, 15),
            spreadRadius: -5,
          ),
          BoxShadow(
            color: PremiumTheme.primaryRed.withOpacity(0.15),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  vendor.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontSize: isMobile ? 28 : 40,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.8,
                        height: 1.1,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                ),
              ),
              if (vendor.verified)
                Container(
                  margin: const EdgeInsets.only(left: 12),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.green.withOpacity(0.2),
                        Colors.green.withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.green.withOpacity(0.4),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        color: Colors.green[300],
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Verified',
                        style: TextStyle(
                          color: Colors.green[300],
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.amber.withOpacity(0.25),
                      Colors.amber.withOpacity(0.15),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.amber.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Colors.amber,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${vendor.rating.toStringAsFixed(1)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${vendor.totalReviews} reviews',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            vendor.shortDescription,
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              height: 1.6,
              fontSize: isMobile ? 14 : 15,
              fontWeight: FontWeight.w500,
            ),
            maxLines: isMobile ? 2 : 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          // Quick stats – optimized for mobile
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HeroStatChip(
                icon: Icons.star_rounded,
                label: 'Rating',
                value: vendor.rating.toStringAsFixed(1),
                isMobile: isMobile,
              ),
              _HeroStatChip(
                icon: Icons.reviews_rounded,
                label: 'Reviews',
                value: '${vendor.totalReviews}',
                isMobile: isMobile,
              ),
              _HeroStatChip(
                icon: Icons.inventory_2_rounded,
                label: 'Products',
                value: '${vendor.productCount}',
                isMobile: isMobile,
              ),
              _HeroStatChip(
                icon: Icons.schedule_rounded,
                label: 'Since',
                value: '${vendor.establishedYear}',
                isMobile: isMobile,
              ),
            ],
          ),
          if (vendor.categories.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: vendor.categories.take(4).map((category) {
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 10 : 12,
                    vertical: isMobile ? 6 : 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.category_rounded,
                        size: isMobile ? 12 : 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        category,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: isMobile ? 11 : 12,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 16),
          ...rows.map((row) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(
                    row.icon,
                    color: Colors.white70,
                    size: isMobile ? 16 : 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.label,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: isMobile ? 11 : 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        GestureDetector(
                          onTap: row.action,
                          child: Text(
                            row.value,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isMobile ? 12 : 13,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (row.action != null)
                    Icon(
                      Icons.arrow_outward_rounded,
                      color: Colors.white70,
                      size: isMobile ? 14 : 16,
                    ),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _HeroActionButton(
                icon: Icons.phone_rounded,
                label: 'Call Now',
                onPressed: () => onCall(vendor.phone),
                isPrimary: true,
              ),
              _HeroActionButton(
                icon: Icons.email_rounded,
                label: 'Email',
                onPressed: () => onMail(vendor.email),
              ),
              if (vendor.website.isNotEmpty)
                _HeroActionButton(
                  icon: Icons.language_rounded,
                  label: 'Website',
                  onPressed: () => _launchWebsite(vendor.website),
                ),
              _HeroActionButton(
                icon: Icons.share_rounded,
                label: 'Share',
                onPressed: () => _showShareSheet(context, vendor),
              ),
            ],
          ),
          ],
        ),
      ),
    );
  }

  void _showShareSheet(BuildContext context, VendorDetailModel vendor) {
    final slug = _createSlug(vendor.name);
    final moduleId = widget.moduleId ?? 1; // << correct source

    final url =
        "https://getondial.com/#/vendor/${vendor.id}?moduleId=$moduleId&slug=$slug";

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Share Vendor Link",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!, width: 1.5),
                  color: Colors.grey[50],
                ),
                child: Text(
                  url,
                  style: const TextStyle(fontSize: 13, fontFamily: 'monospace'),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: url));
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("URL copied to clipboard!"),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text("Copy URL"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: PremiumTheme.primaryRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _shareWhatsApp(vendor),
                      icon: const Icon(Icons.phone_rounded, size: 18),
                      label: const Text("WhatsApp"),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.green,
                        side: const BorderSide(color: Colors.green, width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _shareWhatsApp(VendorDetailModel vendor) async {
    final slug = _createSlug(vendor.name);
    final moduleId = widget.moduleId ?? 1;

    final url =
        "https://getondial.com/#/vendor/${vendor.id}?moduleId=$moduleId&slug=$slug";

    final message = "Check out ${vendor.name} on GetOnDial:\n$url";

    final whatsappMobile = Uri.parse(
      "whatsapp://send?text=${Uri.encodeComponent(message)}",
    );
    final whatsappWeb = Uri.parse(
      "https://wa.me/?text=${Uri.encodeComponent(message)}",
    );

    if (await canLaunchUrl(whatsappMobile)) {
      await launchUrl(whatsappMobile, mode: LaunchMode.externalApplication);
    } else {
      await launchUrl(whatsappWeb, mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildGalleryStrip(BuildContext context, VendorDetailModel vendor) {
    final images = vendor.gallery.take(4).toList();
    if (images.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gallery & Coverage',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: images.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              return _GalleryImageCard(imageUrl: images[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHighlightsSection(VendorDetailModel vendor, bool isMobile) {
    final amenities = vendor.amenities.take(6).toList();
    if (amenities.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Amenities',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
                fontSize: 22,
                letterSpacing: -0.5,
                color: Colors.grey[900],
              ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: amenities
              .map(
                (a) => _HighlightChip(
                  label: a,
                  icon: Icons.check_circle_rounded,
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Future<void> _launchPhone(String phone) async {
    final sanitized = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri(
      scheme: 'tel',
      path: sanitized.isNotEmpty ? sanitized : phone,
    );
    await _launchUri(uri);
  }

  Future<void> _launchEmail(String email) async {
    final uri = Uri(scheme: 'mailto', path: email);
    await _launchUri(uri);
  }

  Future<void> _launchWebsite(String url) async {
    final normalized = url.startsWith('http') ? url : 'https://$url';
    await _launchUri(Uri.parse(normalized));
  }

  Future<void> _launchUri(Uri uri) async {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: PremiumTheme.primaryRed,
        unselectedLabelColor: Colors.grey[600],
        indicatorColor: PremiumTheme.primaryRed,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
        tabs: const [
          Tab(text: 'Products'),
          Tab(text: 'About'),
          Tab(text: 'Reviews'),
        ],
      ),
    );
  }

  Widget _buildProductsTabSection(VendorDetailModel vendor, bool isMobile) {
    final moduleId = widget.moduleId;
    final padding = EdgeInsets.symmetric(horizontal: isMobile ? 8 : 0);

    final itemsAsync = (_itemsMode == 'recommended')
        ? ref.watch(
            storeItemsRecommendedProvider(
              StoreItemsArgs(
                storeId: vendor.id,
                offset: 1,
                limit: 30,
                moduleId: moduleId,
              ),
            ),
          )
        : ref.watch(
            storeItemsByCategoryProvider(
              StoreItemsArgs(
                storeId: vendor.id,
                categoryId: 0,
                offset: 1,
                limit: 30,
                type: 'all',
                moduleId: moduleId,
              ),
            ),
          );

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  ToggleButtons(
                    isSelected: [
                      _itemsMode == 'latest',
                      _itemsMode == 'recommended',
                    ],
                    onPressed: (i) {
                      setState(
                        () => _itemsMode =
                            (i == 0) ? 'latest' : 'recommended',
                      );
                    },
                    borderRadius: BorderRadius.circular(10),
                    selectedColor: Colors.white,
                    fillColor: PremiumTheme.primaryRed,
                    borderColor: Colors.grey[300]!,
                    children: const [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          'Latest',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          'Recommended',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        decoration: InputDecoration(
                          hintText: 'Search products...',
                          hintStyle: TextStyle(color: Colors.grey[500]),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: Colors.grey[600],
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Colors.grey[200]!,
                              width: 1.5,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Colors.grey[200]!,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: PremiumTheme.primaryRed,
                              width: 2.5,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: padding,
              child: itemsAsync.when(
                data: (items) {
                  List<ProductModel> list =
                      items.isNotEmpty ? items : vendor.products;
                  final q = _searchCtrl.text.trim().toLowerCase();
                  if (q.isNotEmpty) {
                    list = list
                        .where(
                          (p) =>
                              p.name.toLowerCase().contains(q) ||
                              p.description.toLowerCase().contains(q),
                        )
                        .toList();
                  }
                  if (list.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 80),
                      child: Center(
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.search_off_rounded,
                                size: 64,
                                color: Colors.grey[500],
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'No products found',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    color: Colors.grey[800],
                                    fontWeight: FontWeight.w700,
                                    fontSize: 20,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Try adjusting your search',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final maxWidth = constraints.maxWidth;
                      final columns = _calculateProductColumns(maxWidth);
                      final ratio = _calculateProductAspectRatio(
                        maxWidth,
                        columns,
                      );
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.only(top: isMobile ? 8 : 16),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: isMobile ? 8 : 16,
                          mainAxisSpacing: isMobile ? 8 : 16,
                          childAspectRatio: ratio,
                        ),
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                          return _buildProductCard(list[index]);
                        },
                      );
                    },
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        PremiumTheme.primaryRed,
                      ),
                    ),
                  ),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Items error: $e'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _calculateProductColumns(double width) {
    if (width >= 1400) return 4;
    if (width >= 1024) return 3;
    if (width >= 720) return 2;
    // Keep 2 columns for mobile to maintain grid layout
    return 2;
  }

  double _calculateProductAspectRatio(double width, int columns) {
    if (columns <= 0) return 0.65;
    final totalSpacing = (columns - 1) * 16;
    final itemWidth = (width - totalSpacing) / columns;
    // Adjusted for mobile 2-column layout - more height to prevent overflow
    if (itemWidth >= 400) return 0.78;
    if (itemWidth >= 300) return 0.85;
    if (itemWidth >= 200) return 0.75; // Reduced from 0.9 to give more height
    return 0.7; // Reduced from 0.95 to give more height for mobile
  }

  Widget _buildProductCard(ProductModel product) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Colors.grey[50]!,
          ],
        ),
        border: Border.all(
          color: Colors.grey[200]!,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
            spreadRadius: -2,
          ),
          BoxShadow(
            color: PremiumTheme.primaryRed.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Product Image
          AspectRatio(aspectRatio: 16 / 9, child: _productImage(product)),
          // Product Info
          _productInfo(product),
        ],
      ),
    );
  }

  Widget _productImage(ProductModel product) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CachedNetworkImage(
          imageUrl: product.imageUrl,
          fit: BoxFit.cover,
          placeholder: (_, __) => Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.grey[200]!,
                  Colors.grey[100]!,
                ],
              ),
            ),
            child: Icon(
              Icons.image_rounded,
              size: 48,
              color: Colors.grey[400],
            ),
          ),
          errorWidget: (_, __, ___) => Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.grey[200]!,
                  Colors.grey[100]!,
                ],
              ),
            ),
            child: Icon(
              Icons.image_rounded,
              size: 48,
              color: Colors.grey[400],
            ),
          ),
        ),
        // Subtle gradient overlay at bottom
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.1),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _productInfo(ProductModel product) {
    final description = product.description.trim();
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isVerySmall = screenWidth < 400; // Extra small mobile screens
    
    return Padding(
      padding: EdgeInsets.all(isMobile ? (isVerySmall ? 6 : 7) : 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Category Tag
          if (product.category.isNotEmpty) ...[
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? (isVerySmall ? 6 : 7) : 10,
                vertical: isMobile ? (isVerySmall ? 3 : 3) : 5,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    PremiumTheme.primaryRed.withOpacity(0.15),
                    PremiumTheme.primaryRed.withOpacity(0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: PremiumTheme.primaryRed.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Text(
                product.category,
                style: TextStyle(
                  fontSize: isMobile ? (isVerySmall ? 9 : 10) : 11,
                  fontWeight: FontWeight.w700,
                  color: PremiumTheme.primaryRed,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(height: isMobile ? (isVerySmall ? 4 : 5) : 8),
          ],
          // Product Name
          Text(
            product.name,
            style: TextStyle(
              fontSize: isMobile ? (isVerySmall ? 13 : 14) : 16,
              fontWeight: FontWeight.w800,
              height: 1.15,
              color: Colors.grey[900],
            ),
            maxLines: isVerySmall ? 1 : 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: isMobile ? (isVerySmall ? 4 : 5) : 8),
          // Rating
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? (isVerySmall ? 5 : 6) : 8,
              vertical: isMobile ? (isVerySmall ? 2 : 3) : 4,
            ),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.star_rounded,
                  color: Colors.amber[700],
                  size: isMobile ? (isVerySmall ? 12 : 13) : 16,
                ),
                SizedBox(width: isMobile ? 3 : 4),
                Text(
                  product.rating.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: isMobile ? (isVerySmall ? 11 : 11) : 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
          ),
          // Description - only show on larger mobile screens to prevent overflow
          if (description.isNotEmpty && !isVerySmall) ...[
            SizedBox(height: isMobile ? 3 : 6),
            Text(
              description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: isMobile ? 9 : 12,
                height: 1.2,
              ),
            ),
          ],
          SizedBox(height: isMobile ? (isVerySmall ? 3 : 4) : 6),
          // Price and Action
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  '₹${product.price.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: isMobile ? (isVerySmall ? 14 : 15) : 18,
                    fontWeight: FontWeight.w800,
                    color: PremiumTheme.primaryRed,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (product.inStock)
                Container(
                  padding: EdgeInsets.all(isMobile ? (isVerySmall ? 6 : 7) : 8),
                  decoration: BoxDecoration(
                    color: PremiumTheme.primaryRed,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.shopping_cart_outlined,
                    color: Colors.white,
                    size: isMobile ? (isVerySmall ? 14 : 15) : 18,
                  ),
                )
              else
                Container(
                  padding: EdgeInsets.all(isMobile ? (isVerySmall ? 6 : 7) : 8),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.lock_outline,
                    color: Colors.grey[600],
                    size: isMobile ? (isVerySmall ? 14 : 15) : 18,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAboutTab(VendorDetailModel vendor, bool isMobile) {
    final horizontal = ResponsiveBreakpoints.getHorizontalPadding(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        horizontal,
        24,
        horizontal,
        24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Business hours as chips inside a card
          Text(
            'Business Hours',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 22,
                  letterSpacing: -0.5,
                  color: Colors.grey[900],
                ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(isMobile ? 18 : 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  Colors.grey[50]!,
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.grey[200]!,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                  spreadRadius: -2,
                ),
                BoxShadow(
                  color: PremiumTheme.primaryRed.withOpacity(0.04),
                  blurRadius: 15,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: vendor.businessHours.entries.map((entry) {
                return _ProfileStatChip(
                  icon: Icons.access_time_rounded,
                  label: entry.key,
                  value: entry.value,
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 28),

          // Amenities
          if (vendor.amenities.isNotEmpty) ...[
            Text(
              'Amenities & Services',
              style:
                  Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        fontSize: 22,
                        letterSpacing: -0.5,
                        color: Colors.grey[900],
                      ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: vendor.amenities
                  .map(
                    (amenity) => _HighlightChip(
                      label: amenity,
                      icon: Icons.check_circle_rounded,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 28),
          ],

          // Contact card (same visual language as Business profile)
          Text(
            'Contact',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 22,
                  letterSpacing: -0.5,
                  color: Colors.grey[900],
                ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(isMobile ? 18 : 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  Colors.grey[50]!,
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.grey[200]!,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                  spreadRadius: -2,
                ),
                BoxShadow(
                  color: PremiumTheme.primaryRed.withOpacity(0.04),
                  blurRadius: 15,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ContactRow(
                  icon: Icons.phone_rounded,
                  label: 'Phone',
                  value: vendor.phone,
                  onTap: () => _launchPhone(vendor.phone),
                ),
                const Divider(height: 20, thickness: 1),
                _ContactRow(
                  icon: Icons.email_rounded,
                  label: 'Email',
                  value: vendor.email,
                  onTap: () => _launchEmail(vendor.email),
                ),
                const Divider(height: 20, thickness: 1),
                if (vendor.website.isNotEmpty) ...[
                  _ContactRow(
                    icon: Icons.language_rounded,
                    label: 'Website',
                    value: vendor.website,
                    onTap: () => _launchWebsite(vendor.website),
                  ),
                  const Divider(height: 20, thickness: 1),
                ],
                _ContactRow(
                  icon: Icons.location_on_rounded,
                  label: 'Address',
                  value: vendor.address,
                  onTap: null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildReviewsTab(List<ReviewModel> reviews, bool isMobile) {
    if (kDebugMode) {
      print('[VendorDetailPage] Reviews tab: ${reviews.length} reviews');
    }
    if (reviews.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 80),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.rate_review_rounded,
                  size: 64,
                  color: Colors.grey[500],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'No reviews yet',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.grey[800],
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Be the first to review this store',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final horizontal = ResponsiveBreakpoints.getHorizontalPadding(context);
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(horizontal, 24, horizontal, 24),
      itemCount: reviews.length,
      itemBuilder: (context, index) {
        final review = reviews[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                Colors.grey[50]!,
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.grey[200]!,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 20,
                offset: const Offset(0, 4),
                spreadRadius: -2,
              ),
              BoxShadow(
                color: PremiumTheme.primaryRed.withOpacity(0.03),
                blurRadius: 15,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: PremiumTheme.primaryRed.withOpacity(0.2),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: NetworkCircleAvatar(
                      imageUrl: review.avatar ?? '',
                      radius: 32,
                      backgroundColor: Colors.grey[100]!,
                      fallback: Icon(
                        Icons.person_rounded,
                        size: 32,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                review.customerName,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: Colors.grey[900],
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _formatDate(review.date),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: List.generate(5, (i) {
                            return Container(
                              margin: const EdgeInsets.only(right: 2),
                              child: Icon(
                                i < review.rating.round()
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                size: 18,
                                color: Colors.amber[700],
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey[200]!,
                    width: 1,
                  ),
                ),
                child: Text(
                  review.comment,
                  style: TextStyle(
                    color: Colors.grey[800],
                    height: 1.6,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final diff = DateTime.now().difference(date).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return '$diff days ago';
    if (diff < 30) return '${(diff / 7).floor()} weeks ago';
    return '${(diff / 30).floor()} months ago';
  }
}

// ==================== CUSTOM WIDGETS ==================== //

class _GalleryImageCard extends StatefulWidget {
  final String imageUrl;

  const _GalleryImageCard({required this.imageUrl});

  @override
  State<_GalleryImageCard> createState() => _GalleryImageCardState();
}

class _GalleryImageCardState extends State<_GalleryImageCard> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        transform: Matrix4.identity()..translate(0, isHovered ? -6 : 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isHovered ? 0.2 : 0.1),
              blurRadius: isHovered ? 20 : 10,
              offset: Offset(0, isHovered ? 8 : 2),
            ),
          ],
        ),
        child: AspectRatio(
          aspectRatio: 1.4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CachedNetworkImage(
              imageUrl: widget.imageUrl,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(color: Colors.grey[300]),
              errorWidget: (_, __, ___) => Container(
                color: Colors.grey[300],
                child: Icon(
                  Icons.image_rounded,
                  size: 48,
                  color: Colors.grey[600],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;

  const _HeroActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
  });

  @override
  State<_HeroActionButton> createState() => _HeroActionButtonState();
}

class _HeroActionButtonState extends State<_HeroActionButton> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: widget.isPrimary
              ? PremiumTheme.primaryRed
              : Colors.white.withOpacity(isHovered ? 0.15 : 0.1),
          borderRadius: BorderRadius.circular(10),
          border: widget.isPrimary
              ? null
              : Border.all(
                  color: Colors.white.withOpacity(isHovered ? 0.4 : 0.2),
                  width: 1.5,
                ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(widget.icon, size: 18, color: Colors.white),
                  const SizedBox(width: 6),
                  Text(
                    widget.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HighlightChip extends StatefulWidget {
  final String label;
  final IconData icon;

  const _HighlightChip({required this.label, required this.icon});

  @override
  State<_HighlightChip> createState() => _HighlightChipState();
}

class _HighlightChipState extends State<_HighlightChip> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..scale(isHovered ? 1.05 : 1.0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              PremiumTheme.primaryRed.withOpacity(0.12),
              PremiumTheme.primaryRed.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: PremiumTheme.primaryRed.withOpacity(
              isHovered ? 0.4 : 0.2,
            ),
            width: 1.5,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.icon, size: 16, color: PremiumTheme.primaryRed),
            const SizedBox(width: 6),
            Text(
              widget.label,
              style: const TextStyle(
                color: PremiumTheme.primaryRed,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileStatChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 10 : 12,
        vertical: isMobile ? 6 : 8,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            Colors.grey[50]!,
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: PremiumTheme.primaryRed.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color: PremiumTheme.primaryRed.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: isMobile ? 15 : 17,
            color: PremiumTheme.primaryRed,
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: isMobile ? 12 : 13,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: isMobile ? 11 : 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isMobile;

  const _HeroStatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 10 : 12,
        vertical: isMobile ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: isMobile ? 14 : 16,
            color: Colors.white,
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: isMobile ? 12 : 13,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white70,
              fontSize: isMobile ? 11 : 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final textStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: isMobile ? 13 : 14,
        );
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: PremiumTheme.primaryRed.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: PremiumTheme.primaryRed,
                size: isMobile ? 18 : 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style:
                        Theme.of(context).textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[700],
                              fontSize: isMobile ? 11 : 12,
                            ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: textStyle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.arrow_outward_rounded,
                size: isMobile ? 16 : 18,
                color: PremiumTheme.primaryRed,
              ),
          ],
        ),
      ),
    );
  }
}

class _BusinessInfoRow extends StatefulWidget {
  final _BusinessRow row;
  final VoidCallback? onAction;

  const _BusinessInfoRow({required this.row, required this.onAction});

  @override
  State<_BusinessInfoRow> createState() => _BusinessInfoRowState();
}

class _BusinessInfoRowState extends State<_BusinessInfoRow> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: PremiumTheme.primaryRed.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            widget.row.icon,
            color: PremiumTheme.primaryRed,
            size: 20,
          ),
        ),
        title: Text(
          widget.row.label,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        subtitle: Text(
          widget.row.value,
          style: TextStyle(color: Colors.grey[600], fontSize: 13),
        ),
        trailing: widget.row.action != null
            ? AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isHovered
                      ? PremiumTheme.primaryRed.withOpacity(0.1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_outward_rounded, size: 20),
                  color: PremiumTheme.primaryRed,
                  onPressed: widget.row.action,
                ),
              )
            : null,
      ),
    );
  }
}

class _BusinessRow {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? action;

  const _BusinessRow({
    required this.icon,
    required this.label,
    required this.value,
    this.action,
  });
}
