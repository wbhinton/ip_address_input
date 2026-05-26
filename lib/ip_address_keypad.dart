/// A custom inline numeric keypad and text field designed for seamless IPv4 address entry on both mobile and custom landscape form factors.
library ip_address_keypad;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A custom inline numeric keypad and text field designed for seamless IPv4 address entry.
///
/// This widget completely suppresses the native OS keyboard to provide a consistent
/// numeric entry experience, bypassing locale-specific layout issues (such as missing
/// decimal points in some regions) and adapting to portrait or landscape constraints.
class IpAddressInput extends StatefulWidget {
  /// Callback triggered whenever the input changes or the user completes an octet/action.
  final ValueChanged<String> onCompleted;

  /// The hint text displayed in the IP address text field when it is empty.
  /// Defaults to `'10.0.0.1'`.
  final String hintText;

  /// The initial IP address string value to prepopulate the input field.
  final String? initialValue;

  /// Toggles the visibility of the quick-link access point mode shortcut button.
  /// Defaults to `true`.
  final bool showApModeButton;

  /// The IP address that is automatically entered when tapping the AP Mode shortcut button.
  /// Defaults to `'10.0.0.1'`.
  final String apModeIpAddress;

  /// Creates an [IpAddressInput] widget.
  const IpAddressInput({
    required this.onCompleted,
    this.hintText = '10.0.0.1',
    this.initialValue,
    this.showApModeButton = true,
    this.apModeIpAddress = '10.0.0.1',
    super.key,
  });

  @override
  State<IpAddressInput> createState() => _IpAddressInputState();
}

class _IpAddressInputState extends State<IpAddressInput> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue ?? '');
    _focusNode = FocusNode()..addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {});
  }

  void _handleKeyPress(String value) {
    HapticFeedback.lightImpact();
    final currentText = _controller.text;

    if (value == 'BACKSPACE') {
      if (currentText.isNotEmpty) {
        setState(() {
          _controller.text = currentText.substring(0, currentText.length - 1);
        });
        widget.onCompleted(_controller.text);
      }
      return;
    }

    final segments = currentText.split('.');
    final lastSegment = segments.last;

    if (value == '.') {
      // Prevent starting with a dot, double dots, or exceeding 3 dots (4 octets)
      if (currentText.isNotEmpty &&
          !currentText.endsWith('.') &&
          segments.length < 4) {
        setState(() {
          _controller.text = '$currentText.';
        });
        widget.onCompleted(_controller.text);
      }
    } else {
      // It is a digit
      if (lastSegment.length == 3) {
        // Auto-insert dot and start the next octet if we have room
        if (segments.length < 4) {
          setState(() {
            _controller.text = '$currentText.$value';
          });
          widget.onCompleted(_controller.text);
        }
      } else {
        final newLastSegment = lastSegment + value;
        final val = int.tryParse(newLastSegment);
        if (val != null && val <= 255) {
          setState(() {
            _controller.text = currentText + value;
          });
          widget.onCompleted(_controller.text);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);
    final isLandscape = mediaQuery.orientation == Orientation.landscape;

    final Widget inputField = TextFormField(
      controller: _controller,
      focusNode: _focusNode,
      readOnly: true,
      showCursor: true,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
      decoration: InputDecoration(
        hintText: _focusNode.hasFocus ? null : widget.hintText,
        prefixIcon: const Icon(Icons.dns_outlined),
        suffixIcon: _controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, size: 20),
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  setState(() {
                    _controller.clear();
                  });
                  widget.onCompleted('');
                },
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 12,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
        ),
      ),
    );

    final Widget keypadContainer = Container(
      padding: EdgeInsets.all(isLandscape ? 8 : 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.showApModeButton) ...[
            // Quick-link button for ExpressLRS Access Point mode IP
            InkWell(
              onTap: () {
                HapticFeedback.mediumImpact();
                setState(() {
                  _controller.text = widget.apModeIpAddress;
                });
                widget.onCompleted(widget.apModeIpAddress);
              },
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: isLandscape ? 4 : 8,
                  horizontal: 16,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.wifi_tethering,
                        size: 16,
                        color: theme.colorScheme.secondary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'AP MODE (${widget.apModeIpAddress})',
                        style: TextStyle(
                          color: theme.colorScheme.secondary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: isLandscape ? 4 : 8),
            const Divider(height: 1),
            SizedBox(height: isLandscape ? 6 : 12),
          ],

          // Keypad Grid
          _buildKeyboardGrid(theme),
        ],
      ),
    );

    if (isLandscape) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left side: Keypad
          Expanded(flex: 5, child: keypadContainer),
          const SizedBox(width: 16),
          // Right side: TextFormField
          Expanded(flex: 6, child: inputField),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [inputField, const SizedBox(height: 16), keypadContainer],
    );
  }

  Widget _buildKeyboardGrid(ThemeData theme) {
    final mediaQuery = MediaQuery.of(context);
    final isLandscape = mediaQuery.orientation == Orientation.landscape;
    final double buttonHeight = isLandscape ? 38.0 : 54.0;

    Widget buildRow(List<Widget> children) {
      return Padding(
        padding: EdgeInsets.only(bottom: isLandscape ? 4.0 : 8.0),
        child: Row(
          children: children.map((child) => Expanded(child: child)).toList(),
        ),
      );
    }

    Widget makeButton(
      String label, {
      bool isBackspace = false,
      bool isAction = false,
    }) {
      return SizedBox(
        height: buttonHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: _buildKey(
            label,
            theme,
            isBackspace: isBackspace,
            isAction: isAction,
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        buildRow([makeButton('1'), makeButton('2'), makeButton('3')]),
        buildRow([makeButton('4'), makeButton('5'), makeButton('6')]),
        buildRow([makeButton('7'), makeButton('8'), makeButton('9')]),
        buildRow([
          makeButton('.', isAction: true),
          makeButton('0'),
          makeButton('⌫', isBackspace: true),
        ]),
      ],
    );
  }

  Widget _buildKey(
    String label,
    ThemeData theme, {
    bool isBackspace = false,
    bool isAction = false,
  }) {
    // Modern color choices for keys based on theme and action type
    final Color keyColor = isBackspace
        ? theme.colorScheme.errorContainer.withValues(alpha: 0.3)
        : (isAction
              ? theme.colorScheme.primaryContainer.withValues(alpha: 0.5)
              : theme.colorScheme.surfaceContainerLow);

    final Color textColor = isBackspace
        ? theme.colorScheme.onErrorContainer
        : (isAction
              ? theme.colorScheme.onPrimaryContainer
              : theme.colorScheme.onSurface);

    return Material(
      color: keyColor,
      borderRadius: BorderRadius.circular(12),
      elevation: 0.5,
      child: InkWell(
        onTap: () => _handleKeyPress(isBackspace ? 'BACKSPACE' : label),
        borderRadius: BorderRadius.circular(12),
        child: Center(
          child: isBackspace
              ? Icon(Icons.backspace_outlined, size: 22, color: textColor)
              : Text(
                  label,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
        ),
      ),
    );
  }
}
