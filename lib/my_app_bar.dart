// dart
import 'dart:math' as math;
import 'package:flutter/material.dart';

class MyAppBar extends StatefulWidget {
  const MyAppBar({super.key});

  @override
  State<MyAppBar> createState() => _MyAppBarState();
}

class _MyAppBarState extends State<MyAppBar> {
  final GlobalKey _moreKey = GlobalKey();
  OverlayEntry? _overlayEntry;
  final ValueNotifier<int?> _expandedIndex = ValueNotifier<int?>(null);

  // false -> next show = overlay, true -> next show = dialog
  bool _showDialogNext = false;

  final List<String> _menuItems = ['Profil', 'Ayarlar', 'Çıkış'];
  final Map<String, List<String>> _submenus = {
    'Profil': ['Profil Bilgileri', 'Düzenle'],
    'Ayarlar': ['Tema', 'Bildirimler'],
    'Çıkış': ['Çıkış Yap'],
  };

  void _showOverlay() {
    final renderBox = _moreKey.currentContext?.findRenderObject() as RenderBox?;
    final overlayBox = Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (renderBox == null || overlayBox == null) return;

    final offset = renderBox.localToGlobal(Offset.zero, ancestor: overlayBox);
    final size = renderBox.size;
    final parentContext = context;

    final double screenWidth = overlayBox.size.width;
    final double screenHeight = overlayBox.size.height;
    final double desiredWidth = 320.0;
    final double horizontalMargin = 8.0;
    final double menuWidth = math.min(desiredWidth, screenWidth - horizontalMargin * 2);
    final double maxMenuHeight = math.min(400.0, screenHeight - horizontalMargin * 2);

    double preferredLeft = offset.dx + size.width / 2 - menuWidth / 2;
    double left = preferredLeft.clamp(horizontalMargin, screenWidth - menuWidth - horizontalMargin);

    final double spaceBelow = screenHeight - (offset.dy + size.height);
    final double spaceAbove = offset.dy;
    final bool openAbove = spaceBelow < 180.0 && spaceAbove > spaceBelow;
    double top;
    if (openAbove) {
      top = (offset.dy - maxMenuHeight - 6.0).clamp(horizontalMargin, screenHeight - horizontalMargin);
    } else {
      top = offset.dy + size.height + 6.0;
      final double bottomOverflow = top + maxMenuHeight - screenHeight + horizontalMargin;
      if (bottomOverflow > 0) top = math.max(horizontalMargin, top - bottomOverflow);
    }

    _overlayEntry = OverlayEntry(
      builder: (ctx) {
        return Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              _removeOverlay();
            },
            child: Stack(
              children: [
                Positioned(
                  left: left,
                  top: top,
                  width: menuWidth,
                  child: Material(
                    elevation: 8,
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.white,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: 200, maxWidth: menuWidth, maxHeight: maxMenuHeight),
                      child: ValueListenableBuilder<int?>(
                        valueListenable: _expandedIndex,
                        builder: (context, expanded, _) {
                          return SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: List.generate(_menuItems.length, (index) {
                                final title = _menuItems[index];
                                final submenu = _submenus[title] ?? [];
                                final isExpanded = expanded == index;
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        if (isExpanded) {
                                          _expandedIndex.value = null;
                                        } else {
                                          _expandedIndex.value = index;
                                        }
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                                        child: Row(
                                          children: [
                                            Expanded(child: Text(title)),
                                            if (submenu.isNotEmpty)
                                              Icon(isExpanded ? Icons.expand_less : Icons.expand_more, size: 20),
                                          ],
                                        ),
                                      ),
                                    ),
                                    if (index != _menuItems.length - 1) const Divider(height: 1),
                                    AnimatedCrossFade(
                                      firstChild: const SizedBox.shrink(),
                                      secondChild: Column(
                                        children: submenu.map((sub) {
                                          return InkWell(
                                            onTap: () {
                                              _removeOverlay(); // seçince overlay kapanır ve sıradaki dialog olur
                                              ScaffoldMessenger.of(parentContext).showSnackBar(
                                                SnackBar(content: Text('$sub seçildi')),
                                              );
                                            },
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                                              child: Row(
                                                children: [
                                                  const SizedBox(width: 4),
                                                  Expanded(child: Text(sub, style: const TextStyle(color: Colors.black87))),
                                                ],
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                      crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                                      duration: const Duration(milliseconds: 180),
                                    ),
                                  ],
                                );
                              }),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
    // overlay gösterildiğinde bir sonraki gösterim dialog olacak
    _showDialogNext = true;
  }

  void _removeOverlay() {
    _expandedIndex.value = null;
    _overlayEntry?.remove();
    _overlayEntry = null;
    // overlay kapandıktan sonra sıradaki gösterim dialog olsun
    _showDialogNext = true;
  }

  @override
  void dispose() {
    _removeOverlay();
    _expandedIndex.dispose();
    super.dispose();
  }

  Future<void> _showDialogOnce() async {
    final parentContext = context;
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320, maxHeight: 420),
            child: ListView(
              shrinkWrap: true,
              children: _menuItems.map((title) {
                final submenu = _submenus[title] ?? [];
                return ExpansionTile(
                  title: Text(title),
                  children: submenu.map((sub) {
                    return ListTile(
                      title: Text(sub),
                      onTap: () {
                        Navigator.of(dialogContext).pop();
                        ScaffoldMessenger.of(parentContext).showSnackBar(
                          SnackBar(content: Text('$sub seçildi')),
                        );
                      },
                    );
                  }).toList(),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
    // dialog kapandıktan sonra sıradaki gösterim overlay olsun
    _showDialogNext = false;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.blue[500],
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(42), bottomRight: Radius.circular(42)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
            icon: const Icon(Icons.menu, color: Colors.white),
          ),
          const SizedBox(width: 16.0),
          const SelectableText('Okunaklı Kod Yazımı', style: TextStyle(color: Colors.white, fontSize: 20.0)),
          const Spacer(),
          Container(
            key: _moreKey,
            child: IconButton(
              icon: const Icon(Icons.more_vert, color: Colors.white),
              onPressed: () async {
                if (_overlayEntry != null) {
                  // overlay açıkken kapat, eğer sıra dialog ise hemen dialog aç
                  _removeOverlay();
                  if (_showDialogNext) {
                    await _showDialogOnce();
                  }
                } else {
                  if (_showDialogNext) {
                    await _showDialogOnce();
                  } else {
                    _showOverlay();
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
