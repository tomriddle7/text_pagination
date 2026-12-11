import 'dart:ui';
import 'package:flutter/painting.dart';

class Pagination {
  static String _rawText = '';
  static List<int> _textIdx = [];

  static double _pageHeight = 0.0;
  static double _pageWidth = 0.0;
  static String _fontName = 'Roboto';
  static double _fontSize = 26.0;
  static double _letterSpacing = 3.0;
  static double _height = 1.5;
  static TextScaler? _textScaler;

  // 반각(영문·숫자·공백·특수문자) 판별용 정규식을 상수로 1회만 컴파일
  // 하이픈(-)을 이스케이프하여 의도치 않은 ASCII 범위 매칭 버그 수정
  static final RegExp _halfWidthCharRegExp =
      RegExp(r'[A-Za-z0-9 ,.<>/?!@#$%^&*()_=+\\|\-]');

  static int pageLength() {
    return _textIdx.length;
  }

  static String pageText(int value) {
    if (_textIdx.isEmpty || value < 0 || value >= _textIdx.length) {
      return '';
    }
    final int start = value == 0 ? 0 : _textIdx[value - 1];
    final int end = _textIdx[value];
    return _rawText.substring(start, end);
  }

  static bool setStyle(
    String font,
    double fSize,
    double lSpacing,
    double fHeight, {
    TextScaler? textScaler,
  }) {
    return setPage(
      _rawText,
      _pageHeight,
      _pageWidth,
      font,
      fSize,
      lSpacing,
      fHeight,
      textScaler: textScaler ?? _textScaler,
    );
  }

  static bool setPage(
    String text,
    double pgHeight,
    double pgWidth,
    String font,
    double fSize,
    double lSpacing,
    double fHeight, {
    TextScaler? textScaler,
  }) {
    _rawText = text;
    _textIdx.clear();

    _pageHeight = pgHeight;
    _pageWidth = pgWidth;
    _fontName = font;
    _fontSize = fSize;
    _letterSpacing = lSpacing;
    _height = fHeight;
    _textScaler = textScaler;

    if (text.isEmpty || pgHeight <= 0 || pgWidth <= 0) {
      return true;
    }

    final TextScaler effectiveTextScaler = textScaler ??
        TextScaler.linear(PlatformDispatcher.instance.textScaleFactor);

    final TextPainter textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textScaler: effectiveTextScaler,
      text: TextSpan(
        text: '가',
        style: TextStyle(
          fontFamily: _fontName,
          fontSize: _fontSize,
          letterSpacing: _letterSpacing,
          height: _height,
        ),
      ),
    );

    textPainter.layout(maxWidth: pgWidth);

    final double lineHeight = textPainter.preferredLineHeight;
    final double charWidth = textPainter.width;
    textPainter.dispose();

    // 화면이 작거나 폰트가 클 때 0 이하가 되는 현상 방지 (최소 1 보장)
    final int rawLines = lineHeight > 0 ? (pgHeight ~/ lineHeight) - 1 : 1;
    final int rawChars = charWidth > 0 ? (pgWidth ~/ charWidth) - 1 : 1;
    final int lineNumberPerPage = rawLines < 1 ? 1 : rawLines;
    final int charNumberPerLine = rawChars < 1 ? 1 : rawChars;

    // 동기 계산으로 완료를 보장한 뒤 반환 (Race Condition 제거)
    _textIdx = _getPageOffsets(text, lineNumberPerPage, charNumberPerLine);
    return true;
  }

  static List<int> _getPageOffsets(
    String text,
    int lineNumber,
    int charNumber,
  ) {
    final List<int> offsets = [];
    if (text.isEmpty) {
      return offsets;
    }

    double lineText = 0;
    int lineCount = 0;

    for (int i = 0; i < text.length; i++) {
      if (lineCount >= lineNumber) {
        lineCount = 0;
        offsets.add(i);
      }

      final String char = text[i];
      if (char == '\n') {
        lineText = 0;
        lineCount++;
        continue;
      }

      lineText += _halfWidthCharRegExp.hasMatch(char) ? 0.5 : 1.0;

      if (lineText >= charNumber) {
        lineText = 0;
        lineCount++;
      }
    }

    // 마지막 오프셋을 text.length로 추가하여 마지막 글자·마지막 페이지 누락 방지
    if (offsets.isEmpty || offsets.last < text.length) {
      offsets.add(text.length);
    }

    return offsets;
  }
}