/// Short spoken answers to an open card («أكّد»، «إلغاء») and the words that end a voice
/// conversation («وقف»). Anything longer or different is a request and goes to the assistant.
library;

enum VoiceCommandKind { confirm, cancel, stop }

class VoiceCommand {
  const VoiceCommand(this.kind, {this.all = false});

  final VoiceCommandKind kind;

  /// «أكّد الكل»: every card still waiting, not only the first.
  final bool all;
}

const _confirm = {
  'اكد', 'اكدها', 'اكده', 'اكدهم', 'تاكيد', 'تمام', 'موافق', 'ماشي', 'نفذ', 'نفذها', 'نفذهم', 'اه', 'ايوه', 'ايوا',
  'ايوة', 'نعم', 'يلا', 'اوكي', 'ok', 'okay', 'صح', 'اعتمد', 'احفظ', 'confirm', 'yes',
};
const _cancel = {'الغي', 'الغيها', 'الغيهم', 'الغاء', 'لا', 'لاء', 'بلاش', 'كنسل', 'cancel', 'no'};
const _stop = {'وقف', 'سكر', 'باي', 'stop'};
/// Only after a «لا» («لا تنفذ»): alone they are not an answer.
const _negated = {'تنفذ', 'تنفذها', 'تنفذهم', 'تاكد', 'تعمل', 'تعملها', 'تسجل', 'تسجلها', 'تحفظ'};
const _all = {'الكل', 'كلهم', 'كلها', 'all'};
const _filler = {'يا', 'حسبه', 'لو', 'سمحت', 'بالله', 'خلاص', 'هاي', 'هاد', 'هذا', 'هذه', 'البطاقه', 'please'};

/// Null when [words] is not one of the short answers.
VoiceCommand? parseVoiceCommand(String words) {
  final tokens = normalizeArabic(words).split(' ').where((t) => t.isNotEmpty && !_filler.contains(t)).toList();
  if (tokens.isEmpty || tokens.length > 4) return null;
  final all = tokens.any(_all.contains);
  if (tokens.any(_cancel.contains) && tokens.every((t) => _cancel.contains(t) || _confirm.contains(t) || _all.contains(t) || _negated.contains(t))) {
    // «لا تنفذ»، «لا، الغي»: a «لا» wins over the confirm words next to it.
    return VoiceCommand(VoiceCommandKind.cancel, all: all);
  }
  if (tokens.every((t) => _confirm.contains(t) || _all.contains(t)) && tokens.any(_confirm.contains)) {
    return VoiceCommand(VoiceCommandKind.confirm, all: all);
  }
  if (tokens.every(_stop.contains)) return const VoiceCommand(VoiceCommandKind.stop);
  return null;
}

/// Without marks, with the hamza forms, taa marbuta and alif maqsura folded, and no punctuation:
/// how speech recognition and typing differ for the same word.
String normalizeArabic(String text) => text
    .toLowerCase()
    .replaceAll(RegExp('[ً-ْٰـ]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي')
    .replaceAll('ؤ', 'و')
    .replaceAll('ئ', 'ي')
    .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
