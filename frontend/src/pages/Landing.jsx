import { useEffect, useRef, useState } from "react";
import { Link } from "react-router-dom";
import { AppDownloadButton, AppDownloadSection, AppVersion } from "../components/AppDownload";
import HisbahLogo from "../components/HisbahLogo";
import Icon from "../components/Icon";
import { session } from "../services/apiClient";
import { monthsLabel, usePublicPlans } from "../services/subscriptions";
import { arCount, centsOf } from "../lib/format";
import "../styles/landing.css";

// The screens on this page are the app's own screens (public/screens), rendered from the real
// Flutter widgets with a sample shop's data (mobile/tool/store). Every claim is something the app
// does today; the tour follows the app's own bottom bar so a visitor learns where things are.

const NAV = [
  ["#tour", "جولة في التطبيق"],
  ["#offline", "بدون إنترنت"],
  ["#pricing", "الأسعار"],
  ["#app", "التنزيل"],
  ["#faq", "الأسئلة"],
];

const SCREEN = { width: 540, height: 960 };

/** The app's bottom bar, in its order (start → end): Home, Customers, Sell, Stock, More. */
const TABS = [
  {
    id: "home",
    label: "الرئيسية",
    icon: "home",
    title: "يومك كله بنظرة",
    points: ["مبيعات اليوم وعدد الفواتير", "النقدي والآجل كل واحد لحاله", "صافي ربح اليوم بعد التكلفة والالتزامات", "الديون المستحقة وعدد الزبائن المدينين"],
    shot: { src: "/screens/home.webp", alt: "شاشة الرئيسية: مبيعات اليوم 204 شيكل في 6 فواتير، النقدي والآجل، صافي الربح والديون المستحقة" },
    inside: {
      src: "/screens/alerts-crop.webp",
      width: 600,
      height: 694,
      caption: "جرس التنبيهات: ديون متأخرة، بضاعة تحت الحد، وموردون لم تُسدَّد فواتيرهم.",
      alt: "شاشة التنبيهات: ديون الزبائن وما عليك للموردين، ديون متأخرة وبضاعة تحت الحد",
    },
  },
  {
    id: "customers",
    label: "الزبائن",
    icon: "customers",
    title: "مين عليه، وكم",
    points: ["الباقي على كل زبون، والمتأخر منه", "حد دين لكل زبون", "قبض دفعة وتسجيل دين قديم من الدفتر الورقي", "كشف الحساب يُرسل على واتساب"],
    shot: { src: "/screens/customers.webp", alt: "شاشة الزبائن: قائمة الزبائن والمبلغ الباقي على كل واحد" },
    inside: {
      src: "/screens/statement-crop.webp",
      width: 600,
      height: 533,
      caption: "داخل الزبون: الباقي عليه، المتأخر، حد الدين، وزر إرسال الكشف على واتساب.",
      alt: "صفحة زبون: الباقي عليه 217 شيكل، متأخر 113، حد الدين 400، وأزرار قبض دفعة وإرسال الكشف على واتساب",
    },
  },
  {
    id: "sell",
    label: "بيع",
    icon: "plus",
    center: true,
    title: "السلة والدفع",
    points: ["امسح الباركود بالكاميرا أو ابحث بالاسم", "غيّر السعر والكمية، أو بِع الكرتونة كاملة", "علّق السلة وخدّم زبوناً ثانياً، ثم ارجع لها", "الأصناف بالكيلو تُوزن حتى الغرام"],
    shot: { src: "/screens/sell.webp", alt: "شاشة البيع: أصناف في السلة بسعر القطعة والكمية، وزر الكرتونة، والإجمالي 110 شيكل وزرّا الدفع والتعليق" },
    inside: {
      src: "/screens/pay-crop.webp",
      width: 600,
      height: 489,
      caption: "شاشة الدفع: مدفوع كامل أو جزئي أو دين، ونقداً أو بال باي أو جوال باي أو بنك فلسطين.",
      alt: "شاشة الدفع: طريقة البيع مدفوع كامل أو جزئي أو دين، ووسيلة الدفع نقداً أو بال باي أو جوال باي أو بنك فلسطين",
    },
  },
  {
    id: "stock",
    label: "المخزن",
    icon: "products",
    title: "كم عندك، وبكم",
    points: ["قيمة البضاعة بسعر الشراء وبسعر البيع", "كل صنف بالكراتين والقطع", "فلاتر: منخفض، سالب، موقوف", "إضافة بضاعة من المورد مع فاتورته"],
    shot: { src: "/screens/stock.webp", alt: "شاشة المخزن: قيمة البضاعة 59,175 شيكل بسعر الشراء، وجدول الأصناف بالكراتين وعدد القطع وسعر القطعة" },
    inside: {
      src: "/screens/product-crop.webp",
      width: 600,
      height: 717,
      caption: "داخل الصنف: الكمية الآن، سعر القطعة والكرتونة، وكل حركة بيع وشراء.",
      alt: "صفحة صنف: 40 قطعة موجودة، سعر القطعة 5 شيكل، كرتونة 40 قطعة بـ 240، وحركات البيع والشراء",
    },
  },
  {
    id: "more",
    label: "المزيد",
    icon: "menu",
    title: "إعدادات المحل",
    points: ["الموظفون: دعوة، تغيير الدور، إيقاف", "بيانات المحل التي تظهر على الإيصال", "جرد المحل بعد انقطاع أو كل فترة", "مراجعة الأصناف التي بيعت بأكثر من المسجّل"],
    shot: { src: "/screens/more.webp", alt: "شاشة المزيد: حساب المالك، الموظفون، بيانات المحل، بضاعة قرّبت تخلص، جرد المحل ومخزون سالب للمراجعة" },
  },
];

const FAQ = [
  ["ماذا يحدث إن انقطع الإنترنت؟", "يستمر البيع. الفواتير والدفعات تُحفظ على الجوال وتُرسل وحدها عند عودة الاتصال، ولا يُسجَّل البيع مرتين. إضافة صنف جديد وتعديله يحتاجان اتصالاً."],
  ["أقدر أجرب قبل ما أسجّل؟", "نعم. افتح التطبيق واختر «جرّب التطبيق بمحل تجريبي»: أصناف وزبائن وفواتير جاهزة، بلا تسجيل. وعند إنشاء متجرك تبدأ بفترة تجربة مجانية."],
  ["أبيع بالكيلو وبالقطعة وبالكرتونة، هل يناسبني؟", "نعم. لكل صنف وحدته: قطعة أو كيلو. أصناف الكيلو تُوزن حتى الغرام، وأصناف القطعة يمكن أن تكون لها كرتونة بعدد قطع وسعر خاص."],
  ["ماذا لو أخطأ الموظف في فاتورة؟", "لا تُعدَّل الفاتورة بعد حفظها. يلغيها المالك أو المدير مع كتابة السبب، فيعود المخزون ويُلغى الدين المرتبط، وتبقى في السجل بحالة «ملغاة»."],
  ["من يرى بيانات متجري؟", "أنت وموظفوك فقط، وكل واحد حسب دوره. العمليات المالية مسجّلة باسم من قام بها."],
  ["هل يوجد شيء على الحاسوب؟", "نعم، لوحة إدارة من المتصفح بنفس الحساب: المبيعات والديون والموردون والمخزون. البيع اليومي يكون من الجوال."],
];

const TICK = <Icon name="check" size={16} strokeWidth={2.6} aria-hidden="true" />;

// Until a screen arrives (slow lines are common) its frame shows a soft moving sheen, not a blank.
const markLoaded = (event) => event.currentTarget.setAttribute("data-loaded", "");

function Phone({ src, alt, eager, onOpen }) {
  return (
    <button type="button" className="l-phone" onClick={() => onOpen({ src, alt, ...SCREEN })} aria-label={`تكبير: ${alt}`}>
      <img
        className="l-shot"
        src={src}
        alt=""
        width={SCREEN.width}
        height={SCREEN.height}
        loading={eager ? "eager" : "lazy"}
        fetchPriority={eager ? "high" : undefined}
        decoding="async"
        onLoad={markLoaded}
      />
    </button>
  );
}

function Tour({ onOpen }) {
  const [current, setCurrent] = useState(0);
  const tabs = useRef([]);
  const tab = TABS[current];

  const [touched, setTouched] = useState(false);
  const fetched = useRef(new Set());

  // A tab's screens are fetched when the visitor points at or focuses it, so on a slow line they
  // never compete with the screen being looked at.
  const prefetch = (t) => {
    for (const src of [t.shot.src, t.inside?.src]) {
      if (src && !fetched.current.has(src)) {
        fetched.current.add(src);
        new Image().src = src;
      }
    }
  };

  const select = (i) => {
    setTouched(true);
    setCurrent(i);
  };

  // Arrow keys move along the bar in reading order (right to left); Home and End jump to the ends.
  const onKeyDown = (event) => {
    const next = { ArrowLeft: current + 1, ArrowRight: current - 1, Home: 0, End: TABS.length - 1 }[event.key];
    if (next === undefined) return;
    event.preventDefault();
    const i = (next + TABS.length) % TABS.length;
    select(i);
    tabs.current[i]?.focus();
  };

  return (
    <section id="tour" className="l-tour" aria-labelledby="tour-t">
      <div className="l-wrap">
        <h2 id="tour-t">تعرّف على التطبيق قبل ما تنزّله</h2>
        <p className="l-lead">هذا شريط التطبيق نفسه. اضغط أي قسم لترى شاشته الحقيقية، واضغط الشاشة لتكبيرها.</p>

        <div className="l-bar" role="tablist" aria-label="أقسام التطبيق" onKeyDown={onKeyDown}>
          {TABS.map((t, i) => (
            <button
              key={t.id}
              ref={(el) => (tabs.current[i] = el)}
              type="button"
              role="tab"
              id={`tab-${t.id}`}
              aria-selected={i === current}
              aria-controls="tour-panel"
              tabIndex={i === current ? 0 : -1}
              className={`l-bar-tab${t.center ? " l-center" : ""}`}
              onClick={() => select(i)}
              onPointerEnter={() => prefetch(t)}
              onFocus={() => prefetch(t)}
            >
              <span className="l-bar-ic" aria-hidden="true">
                <Icon name={t.icon} size={t.center ? 24 : 22} strokeWidth={t.center ? 2.4 : 2} />
              </span>
              {t.label}
            </button>
          ))}
        </div>

        <div id="tour-panel" role="tabpanel" aria-labelledby={`tab-${tab.id}`} className="l-panel" key={tab.id}>
          <div className="l-panel-copy">
            <h3>
              {tab.label}: {tab.title}
            </h3>
            <ul className="l-ticks">
              {tab.points.map((p) => (
                <li key={p}>
                  {TICK}
                  {p}
                </li>
              ))}
            </ul>
          </div>
          <Phone src={tab.shot.src} alt={tab.shot.alt} eager={touched} onOpen={onOpen} />
          {tab.inside ? (
            <figure className="l-inside">
              <button type="button" className="l-inside-shot" onClick={() => onOpen(tab.inside)} aria-label={`تكبير: ${tab.inside.alt}`}>
                <img
                  className="l-shot"
                  src={tab.inside.src}
                  alt=""
                  width={tab.inside.width}
                  height={tab.inside.height}
                  loading={touched ? "eager" : "lazy"}
                  decoding="async"
                  onLoad={markLoaded}
                />
              </button>
              <figcaption>{tab.inside.caption}</figcaption>
            </figure>
          ) : null}
        </div>
      </div>
    </section>
  );
}

// ---------- prices: whatever the platform admin has priced and turned on (/public/plans) ----------

/** "50.00" → "50", "41.67" → "41.67", 1250 → "1,250": agorot only when there are some. */
const priceText = (cents) => {
  const whole = String(Math.floor(cents / 100)).replace(/\B(?=(\d{3})+(?!\d))/g, ",");
  return cents % 100 ? `${whole}.${String(cents % 100).padStart(2, "0")}` : whole;
};
const currencySign = (code) => (code === "ILS" ? "₪" : code);

const staffText = (n) =>
  n === 0 ? "المالك وحده، بلا موظفين" : `المالك ومعه حتى ${arCount(n, { one: "موظف واحد", two: "موظفَين", few: "موظفين", many: "موظفاً" })}`;
const productsText = (n) => `حتى ${arCount(n, { one: "صنف واحد", two: "صنفين", few: "أصناف", many: "صنفاً" })}`;

function PlanRow({ plan, monthly, features }) {
  const cents = centsOf(plan.price);
  const sign = currencySign(plan.currency);
  const months = plan.duration_months;
  // Against paying the monthly plan for as long: only when there is a monthly plan in the same currency.
  const saving = monthly && monthly.currency === plan.currency && months > 1 ? centsOf(monthly.price) * months - cents : 0;
  const missing = Object.keys(features).filter((code) => !plan.features.includes(code));
  const limits = [
    plan.limits.max_employees != null ? staffText(plan.limits.max_employees) : null,
    plan.limits.max_products != null ? productsText(plan.limits.max_products) : null,
    missing.length ? `بدون: ${missing.map((code) => features[code]).join("، ")}` : null,
  ].filter(Boolean);

  return (
    <li className="l-plan">
      <div className="l-plan-name">
        <h3>{plan.name}</h3>
        <span>{monthsLabel(months)}</span>
      </div>
      <p className="l-plan-price">
        <span className="m">{priceText(cents)}</span> <span className="l-cur">{sign}</span>
      </p>
      <p className="l-plan-math">
        {months > 1 ? (
          <>
            يعني <span className="m">{priceText(Math.round(cents / months))}</span> {sign} بالشهر
            {saving > 0 ? (
              <>
                <br />
                <b>
                  توفّر <span className="m">{priceText(saving)}</span> {sign}
                </b>{" "}
                عن الدفع شهراً بشهر
              </>
            ) : null}
          </>
        ) : (
          "تدفع شهراً بشهر"
        )}
      </p>
      <div className="l-plan-limits">
        {limits.map((line) => (
          <p key={line}>{line}</p>
        ))}
        {plan.description ? <p className="l-plan-desc">{plan.description}</p> : null}
      </div>
    </li>
  );
}

function Pricing({ plans, signedIn }) {
  const list = plans.data?.data ?? [];
  const features = plans.data?.meta?.features ?? {};
  const trialDays = plans.data?.meta?.trial_days ?? 0;
  const monthly = list.find((p) => p.duration_months === 1);
  const allFeatures = list.every((p) => Object.keys(features).every((code) => p.features.includes(code)));
  const noProductLimit = list.every((p) => p.limits.max_products == null);

  const shared = [
    "البيع والديون والمخزن، ويكمل البيع بدون إنترنت",
    "لوحة إدارة من الحاسوب بنفس الحساب",
    ...(noProductLimit ? ["أصناف بلا حد"] : []),
    ...(allFeatures ? Object.values(features) : []),
  ];

  return (
    <section id="pricing" className="l-pricing" aria-labelledby="pricing-t">
      <div className="l-wrap">
        <h2 id="pricing-t">كم الاشتراك؟</h2>
        {plans.isPending ? (
          <ul className="l-prices" aria-busy="true" aria-label="الأسعار قيد التحميل">
            {[0, 1, 2].map((i) => (
              <li key={i} className="l-plan l-plan-sk" />
            ))}
          </ul>
        ) : plans.isError ? (
          <div className="l-prices-error" role="alert">
            <p>تعذّر تحميل الأسعار. تأكّد من الاتصال ثم أعد المحاولة.</p>
            <button type="button" className="l-btn l-outline" onClick={() => plans.refetch()}>
              أعد المحاولة
            </button>
          </div>
        ) : (
          <>
            {trialDays > 0 ? (
              <p className="l-lead">
                أول {arCount(trialDays, { one: "يوم", two: "يومين", few: "أيام", many: "يوماً" })} مجاناً من يوم إنشاء متجرك، بلا دفع. بعدها تختار المدة التي تناسبك:
              </p>
            ) : null}
            <ul className="l-prices">
              {list.map((plan) => (
                <PlanRow key={plan.id} plan={plan} monthly={monthly} features={features} />
              ))}
            </ul>
            <div className="l-prices-foot">
              <div>
                <h3>في كل باقة</h3>
                <ul className="l-ticks">
                  {shared.map((line) => (
                    <li key={line}>
                      {TICK}
                      {line}
                    </li>
                  ))}
                </ul>
              </div>
              <div>
                <h3>كيف تشترك</h3>
                <p>
                  بعد إنشاء متجرك، اطلب الباقة من{" "}
                  <Link to={signedIn ? "/settings" : "/login"}>لوحة الإدارة</Link> على الحاسوب: الإعدادات، ثم الاشتراك. يبدأ اشتراكك بعد تأكيد الدفع، ولو طلبته قبل نهاية التجربة أو
                  الاشتراك تُضاف المدة بعدها.
                </p>
              </div>
            </div>
          </>
        )}
      </div>
    </section>
  );
}

function Lightbox({ image, onClose }) {
  const ref = useRef(null);
  useEffect(() => {
    const dialog = ref.current;
    if (!dialog) return;
    if (image && !dialog.open) dialog.showModal();
    if (!image && dialog.open) dialog.close();
  }, [image]);
  return (
    <dialog
      ref={ref}
      className="l-lightbox"
      aria-label={image?.alt ?? "صورة من التطبيق"}
      onClose={onClose}
      onClick={(event) => event.target === ref.current && onClose()}
    >
      {image ? (
        <>
          <img src={image.src} alt={image.alt} width={image.width} height={image.height} />
          <button type="button" className="l-lightbox-close" onClick={onClose} aria-label="إغلاق">
            <Icon name="close" size={22} />
          </button>
        </>
      ) : null}
    </dialog>
  );
}

/** The public landing page (Arabic only). */
export default function Landing() {
  const [scrolled, setScrolled] = useState(false);
  const [zoomed, setZoomed] = useState(null);
  // A stored session swaps «sign in / create a store» for the dashboard. An expired token is
  // caught by the dashboard's first call (401 → /login?expired=1), so it is not checked here.
  const [signedIn] = useState(() => Boolean(session.token()));
  const storeName = signedIn ? session.user()?.store?.name : null;
  const plans = usePublicPlans();
  // No priced plan yet (or an API older than /public/plans): no price section and no link to it.
  const hasPrices = plans.isError ? plans.error?.status !== 404 : plans.isPending || (plans.data?.data?.length ?? 0) > 0;
  const nav = hasPrices ? NAV : NAV.filter(([href]) => href !== "#pricing");

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 8);
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => window.removeEventListener("scroll", onScroll);
  }, []);

  return (
    <div className="lp">
      <a href="#main" className="skip-link">
        تخطَّ إلى المحتوى
      </a>
      <header className={scrolled ? "l-head l-scrolled" : "l-head"}>
        <div className="l-wrap l-head-row">
          <Link to="/" className="l-brand" aria-label="حسبة — الصفحة الرئيسية">
            <HisbahLogo size={30} />
          </Link>
          <nav className="l-nav" aria-label="أقسام الصفحة">
            {nav.map(([href, label]) => (
              <a key={href} href={href}>
                {label}
              </a>
            ))}
          </nav>
          <div className="l-head-actions">
            {signedIn ? (
              <Link to="/dashboard" className="l-btn l-primary">
                لوحة التحكم
              </Link>
            ) : (
              <>
                <Link to="/login" className="l-btn l-quiet">
                  تسجيل الدخول
                </Link>
                <Link to="/join" className="l-btn l-primary">
                  أنشئ متجرك
                </Link>
              </>
            )}
          </div>
        </div>
      </header>

      <main id="main">
        <section className="l-hero" aria-labelledby="hero-t">
          <div className="l-wrap l-hero-grid">
            <div className="l-hero-copy">
              <h1 id="hero-t">دفتر محلك، على جوالك</h1>
              <p className="l-hero-lede">
                حسبة تطبيق للبقالات والمحامص ومحلات البهارات. تبيع بالباركود، تسجّل الدين على الزبون، وتعرف كم في المخزن. ويكمل البيع لو انقطع الإنترنت.
              </p>
              <div className="l-actions">
                {signedIn ? (
                  <Link to="/dashboard" className="l-btn l-primary l-big">
                    <span>
                      افتح لوحة التحكم
                      {storeName ? <small> · {storeName}</small> : null}
                    </span>
                  </Link>
                ) : (
                  <AppDownloadButton className="l-btn l-primary l-big" />
                )}
                <a href="#tour" className="l-btn l-outline l-big">
                  شوف التطبيق من جوّا
                </a>
              </div>
              <p className="l-hero-note">
                أندرويد <AppVersion />. بعد التثبيت تقدر تجرّب محلاً تجريبياً بلا تسجيل.
              </p>
              <ul className="l-ticks l-hero-ticks">
                <li>{TICK}يعمل بدون إنترنت</li>
                <li>{TICK}تجربة مجانية عند إنشاء المتجر</li>
                <li>{TICK}بالعربي، وبالشيكل</li>
              </ul>
            </div>
            <Phone src={TABS[0].shot.src} alt={TABS[0].shot.alt} eager onOpen={setZoomed} />
          </div>
        </section>

        <Tour onOpen={setZoomed} />

        <section id="offline" className="l-offline" aria-labelledby="offline-t">
          <div className="l-wrap l-offline-grid">
            <div>
              <h2 id="offline-t">النت قطع؟ كمّل بيع</h2>
              <p className="l-lead">
                أعلى كل شاشة في التطبيق تظهر حالة الاتصال. إن انقطع، تُحفظ الفواتير والدفعات على الجوال، وتُرسل وحدها لما يرجع النت. البيع لا يُسجَّل مرتين.
              </p>
              <p className="l-small">إضافة صنف جديد وتعديله يحتاجان اتصالاً.</p>
            </div>
            <figure className="l-status">
              <img src="/screens/status-crop.webp" alt="أعلى شاشة التطبيق: شعار حسبة واسم المحل، جرس التنبيهات، وحالة الاتصال «متصل»" width={600} height={94} loading="lazy" decoding="async" />
              <figcaption>حالة الاتصال كما تظهر في التطبيق.</figcaption>
            </figure>
          </div>
        </section>

        {hasPrices ? <Pricing plans={plans} signedIn={signedIn} /> : null}

        <AppDownloadSection />
        <div className="l-wrap l-after-app">
          <p>
            ما بدك تسجّل هلّق؟ افتح التطبيق واختر <b>«جرّب التطبيق بمحل تجريبي»</b>. وعندك متجر؟{" "}
            <Link to={signedIn ? "/dashboard" : "/login"}>{signedIn ? "افتح لوحة التحكم" : "ادخل لوحة الإدارة من الحاسوب"}</Link>.
          </p>
        </div>

        <section id="faq" className="l-faq" aria-labelledby="faq-t">
          <div className="l-wrap l-narrow">
            <h2 id="faq-t">أسئلة أصحاب المحلات</h2>
            <div className="l-faq-list">
              {FAQ.map(([q, a], i) => (
                <details key={q} name="faq" open={i === 0}>
                  <summary>
                    <span>{q}</span>
                    <Icon name="plus" size={18} strokeWidth={2.4} className="l-faq-ic" aria-hidden="true" />
                  </summary>
                  <p>{a}</p>
                </details>
              ))}
            </div>
          </div>
        </section>
      </main>

      <footer className="l-foot">
        <div className="l-wrap l-foot-grid">
          <div className="l-foot-brand">
            <HisbahLogo size={30} />
            <p>البيع والدين والمخزن لمحلك، بالعربي.</p>
          </div>
          <nav aria-label="حسبة">
            <a href="#tour">جولة في التطبيق</a>
            {hasPrices ? <a href="#pricing">الأسعار</a> : null}
            <a href="#app">التنزيل</a>
            <a href="#faq">الأسئلة</a>
          </nav>
          <nav aria-label="حسابك">
            {signedIn ? (
              <Link to="/dashboard">لوحة التحكم</Link>
            ) : (
              <>
                <Link to="/login">تسجيل الدخول</Link>
                <Link to="/join">إنشاء متجر</Link>
              </>
            )}
          </nav>
          <nav aria-label="قانوني">
            <Link to="/privacy">سياسة الخصوصية</Link>
            <Link to="/terms">شروط الاستخدام</Link>
            <Link to="/delete-account">حذف الحساب</Link>
          </nav>
        </div>
        <div className="l-wrap l-foot-bottom">
          © <span className="m">2026</span> حسبة
        </div>
      </footer>

      <Lightbox image={zoomed} onClose={() => setZoomed(null)} />
    </div>
  );
}
