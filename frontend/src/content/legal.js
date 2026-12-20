// Owner details for the public /privacy and /terms pages. Every null value is shown on the page as
// «[بانتظار صاحب الخدمة]» until it is filled. Do not publish to Google Play before all are filled
// (docs/release-readiness/LEGAL_INFORMATION_REQUIRED.md). Never invent these values.
export const LEGAL = {
  effectiveDate: "2026-12-20", // e.g. "2026-12-01"
  operatorName: "Abdelmoen Al-Barbari", // legal name of the person or company that runs Hisbah
  operatorAddress: "غزة، فلسطين",
  contactEmail: "aboodbarbari543@gmail.com",
  contactWhatsApp: "+970 59 228 8354",
  minimumAge: "18 سنة", // proposed: 18
  serverRegion: "ألمانيا (فرانكفورت)", // Render + TiDB Cloud regions
  retentionSubscriptionRecords: "تشغيل الخدمة", // how long Hisbah keeps its own subscription/payment records
  retentionTrialHash: "تشغيل الخدمة", // how long the one-trial-per-number hash is kept
  retentionDeletionRequests: "تشغيل الخدمة",
  retentionAdminLogs: "تشغيل الخدمة",
  retentionBackups: "90 يوماً", // e.g. "30 يوماً"
  retentionExpiredStores: "تبقى محفوظة حتى يحذف صاحب المتجر حسابه أو يطلب حذفها", // how long data of a store that never renews is kept
  manualPaymentMethods: null, // e.g. "تحويل بنكي، محفظة جوال"
  refundPolicy: null,
  governingLaw: null,
  complaintsProcess: null,
};
