// Match whole, standalone questions. Mixed shipping requests need the full chat context.
const englishName = [
  /^(?:what(?:s| is) |tell me |can you tell me |may i know |can i know )?(?:your|ur) (?:(?:real|full|brand|ai|bot|chatbot|assistant) )?name$/,
  /^(?:what(?:s| is) |tell me )?(?:(?:the|this) )?(?:ai|bot|chatbot|assistant)s? name$/,
  /^(?:do you have a name|what(?:s| is) (?:the )?name of (?:the|this) (?:ai|assistant|bot|chatbot))$/,
  /^(?:who (?:are you|r u|am i (?:talking|speaking|chatting) (?:to|with))|what (?:are you(?: called)?|(?:should|can|do) i call you)|introduce yourself|tell me about yourself)$/,
  /^(?:are you|r u) (?:an? )?(?:ai|bot|chatbot|gemma|gemini|chat ?gpt|mistral|masar(?: ai)?)$/,
];
const arabicName = [
  /^(?:(?:ما|ما هو|وش|ويش|ايش|شو|شنو|شنهو|ايه|وش هو|ممكن|قل لي|قلي|قول لي|ممكن اعرف) ?)?اسمك(?: ايه| شو| شنو| الحقيقي| الكامل)?$/,
  /^(?:من انت|من انتي|منو انت|منو انتي|من انت يا مسار|مين انت|مين انتي|انت مين|انت من|عرفني بنفسك|عرف نفسك|عرف عن نفسك|ماذا اسميك|كيف اناديك|مع من اتحدث|من معي)$/,
  /^(?:(?:ما|ما هو|وش|ويش|ايش|شو|شنو) )?اسم (?:الذكاء الاصطناعي|المساعد(?: الذكي)?|البوت|الروبوت|البرنامج|الai|ال ai|ai)$/,
  /^(?:هل )?انت(?:ي)? (?:روبوت|ذكاء اصطناعي|شات جي بي تي|chatgpt|gemini|مسار)$/,
];

function normalize(text) {
  return text.normalize('NFKC').toLowerCase()
    .replace(/[\u0640\u064b-\u065f\u0670'’]/gu, '')
    .replace(/[أإآٱ]/gu, 'ا').replace(/ک/g, 'ك').replace(/ی/g, 'ي')
    .replace(/[^\p{L}\p{N}]+/gu, ' ').trim();
}

export function introduction(prompt, locale) {
  const text = normalize(prompt);
  if (!text) return null;
  const greeting = /^(?:hi+|hello+|hey+|good (?:morning|afternoon|evening)|مرحبا|هلا|اهلا(?: وسهلا)?|السلام عليكم(?: ورحمة الله وبركاته)?|صباح الخير|مساء الخير)(?: (?:masar(?: ai)?|مسار))?(?: |$)/u;
  const rest = text.replace(greeting, '');
  const question = rest.replace(/^(?:please|لو سمحت) /, '')
    .replace(/ (?:please|pls|لو سمحت)$/, '');
  if (!rest) {
    if (locale === 'en') return 'Hi! What are you sending?';
    if (locale === 'ar' && !text.startsWith('السلام عليكم')) return 'أهلاً! ماذا سترسل؟';
    if (text.startsWith('السلام عليكم')) return 'وعليكم السلام! ماذا سترسل؟';
    return /[ء-ي]/u.test(text) ? 'أهلاً! ماذا سترسل؟' : 'Hi! What are you sending?';
  }
  const arabic = arabicName.some(rule => rule.test(question));
  if (arabic || englishName.some(rule => rule.test(question))) {
    const speakArabic = locale ? locale === 'ar' : arabic;
    return speakArabic ? 'أنا مسار AI من تريندز.' : 'I’m Masar AI by Treends.';
  }
  return null;
}
