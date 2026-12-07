import { useEffect, useRef, useState } from "react";
import { Link } from "react-router-dom";
import { AppDownloadButton, AppDownloadSection, AppVersion } from "../components/AppDownload";
import HisbahLogo, { HisbahMark } from "../components/HisbahLogo";
import Icon from "../components/Icon";
import { session } from "../services/apiClient";
import "../styles/landing.css";

// Every claim on this page is something the app does today: barcode and weighed sales, cartons,
// partial payment and debt with a per-customer limit, sales and payments kept on the phone while
// offline, the morning summary, the WhatsApp statement, and the web dashboard. Screens are
// illustrations drawn after the app's own screens (mobile/lib/core/theme/hisbah_tokens.dart).

const NAV = [
  ["#day", "جولة في التطبيق"],
  ["#dashboard", "لوحة الإدارة"],
  ["#app", "التنزيل"],
  ["#faq", "الأسئلة"],
];

/* ---------- the phone and its screens ---------- */

function Phone({ clock, children, className = "" }) {
  return (
    <div className={`ph ${className}`}>
      <div className="ph-screen">
        <div className="ph-status">
          <span className="m">{clock}</span>
          <span className="ph-notch" />
          <span className="ph-sig" />
        </div>
        {children}
      </div>
    </div>
  );
}

function AppBar({ title, back }) {
  return (
    <div className="s-bar">
      {back ? <Icon name="arrow" size={16} strokeWidth={2.2} className="s-back" /> : null}
      <b>{title}</b>
    </div>
  );
}

function TabBar({ on }) {
  const tabs = [
    ["home", "الرئيسية"],
    ["barcode", "بيع"],
    ["products", "المخزون"],
    ["customers", "الزبائن"],
  ];
  return (
    <div className="s-tabs">
      {tabs.map(([icon, label]) => (
        <span key={icon} className={icon === on ? "on" : undefined}>
          <Icon name={icon} size={16} strokeWidth={2} />
          {label}
        </span>
      ))}
    </div>
  );
}

function ScreenHome({ notice }) {
  return (
    <div className="scr s-home">
      {notice ? (
        <div className="s-notice">
          <span className="s-notice-ic">
            <HisbahMark size={14} />
          </span>
          <span>
            <b>ملخص الصباح</b>
            <small>
              مبيعات أمس <span className="m">₪1,284</span> · ديون مستحقة اليوم <span className="m">3</span>
            </small>
          </span>
        </div>
      ) : null}
      <div className="s-hero-card">
        <small>مبيعات اليوم</small>
        <b className="m">₪486.50</b>
        <span className="s-split">
          <span>
            نقداً <span className="m">₪392.00</span>
          </span>
          <span>
            ديناً <span className="m">₪94.50</span>
          </span>
        </span>
      </div>
      <div className="s-row2">
        <div className="s-mini">
          <small>ديون على الزبائن</small>
          <b className="m">₪2,140</b>
        </div>
        <div className="s-mini warn">
          <small>قارب على النفاد</small>
          <b>
            <span className="m">4</span> أصناف
          </b>
        </div>
      </div>
      <p className="s-label">دخل اليوم حسب الحساب</p>
      <div className="s-list">
        <div className="s-li">
          <span>صندوق المحل</span>
          <b className="m">₪392.00</b>
        </div>
        <div className="s-li">
          <span>محفظة الجوال</span>
          <b className="m">₪60.00</b>
        </div>
      </div>
      <TabBar on="home" />
    </div>
  );
}

function ScreenScan() {
  return (
    <div className="scr s-scan">
      <div className="s-cam">
        <div className="s-shelf" />
        <div className="s-pack">
          <span className="s-code" />
          <span className="m">6251234567890</span>
        </div>
        <div className="s-frame">
          <i />
          <i />
          <i />
          <i />
          <span className="s-laser" />
        </div>
        <p className="s-cam-hint">وجّه الباركود داخل الإطار</p>
      </div>
      <div className="s-found">
        <span className="s-found-ic">
          <Icon name="check" size={14} strokeWidth={3} />
        </span>
        <span>
          <b>حليب طويل الأجل 1 لتر</b>
          <small>
            <span className="m">2</span> × <span className="m">₪6.50</span> · المسح الثاني زاد الكمية
          </small>
        </span>
        <b className="m">₪13.00</b>
      </div>
      <div className="s-cartbar">
        <span>
          السلة · <span className="m">3</span> أصناف
        </span>
        <b className="m">₪46.50</b>
      </div>
    </div>
  );
}

function ScreenWeigh() {
  return (
    <div className="scr s-weigh">
      <AppBar title="بيع جديد" />
      <div className="s-list dim">
        <div className="s-li">
          <span>حليب طويل الأجل</span>
          <b className="m">₪13.00</b>
        </div>
      </div>
      <div className="s-sheet">
        <span className="s-grip" />
        <b className="s-sheet-t">أدخل الوزن · لوز نيء</b>
        <div className="s-weight">
          <span className="m">0.750</span>
          <small>كغ</small>
        </div>
        <p className="s-calc">
          <span className="m">0.750</span> كغ × <span className="m">₪40.00</span> = <b className="m">₪30.00</b>
        </p>
        <div className="s-keys">
          {["1", "2", "3", "4", "5", "6", "7", "8", "9", ".", "0", "⌫"].map((k) => (
            <span key={k} className="m">
              {k}
            </span>
          ))}
        </div>
        <span className="s-btn">أضف إلى السلة</span>
      </div>
    </div>
  );
}

function ScreenPay() {
  return (
    <div className="scr s-pay">
      <AppBar title="الدفع" back />
      <div className="s-total">
        <small>الإجمالي</small>
        <b className="m">₪64.50</b>
        <span className="s-rule" />
      </div>
      <div className="s-seg">
        <span>نقداً كاملاً</span>
        <span className="on">جزئي</span>
        <span>دين كامل</span>
      </div>
      <div className="s-field">
        <small>المدفوع الآن</small>
        <b className="m">₪20.00</b>
      </div>
      <div className="s-field">
        <small>إلى الحساب</small>
        <b>صندوق المحل</b>
      </div>
      <div className="s-debt">
        <span className="s-avatar">أ</span>
        <span>
          <b>أبو محمد</b>
          <small>
            سقف الدين <span className="m">₪300</span>
          </small>
        </span>
        <span className="s-debt-v">
          <small>دين</small>
          <b className="m">₪44.50</b>
        </span>
      </div>
      <span className="s-btn">تأكيد البيع</span>
    </div>
  );
}

function ScreenOffline() {
  return (
    <div className="scr s-off">
      <AppBar title="المبيعات" />
      <div className="s-banner">
        <span className="s-dot" />
        <span className="s-banner-off">
          لا يوجد اتصال · <span className="m">3</span> عمليات محفوظة على الهاتف
        </span>
        <span className="s-banner-on">عاد الاتصال · أُرسلت كل العمليات</span>
      </div>
      {[
        ["فاتورة · سكر وأرز", "₪27.00", "16:02"],
        ["دفعة من أم خالد", "₪50.00", "16:09"],
        ["فاتورة · لوز نيء", "₪30.00", "16:15"],
      ].map(([t, v, at], i) => (
        <div key={t} className="s-li s-q" style={{ "--q": i }}>
          <span>
            {t}
            <small className="m">{at}</small>
          </span>
          <b className="m">{v}</b>
          <span className="s-qs">
            <Icon name="clock" size={14} strokeWidth={2.2} className="wait" />
            <Icon name="check" size={14} strokeWidth={3} className="sent" />
          </span>
        </div>
      ))}
      <p className="s-note">البيع لا يتوقف، ولا يُسجَّل مرتين.</p>
      <TabBar on="barcode" />
    </div>
  );
}

function ScreenStock() {
  return (
    <div className="scr s-stock">
      <AppBar title="شوكولاتة بالحليب 40غ" back />
      <div className="s-carton">
        <span className="s-box">
          {Array.from({ length: 8 }, (_, i) => (
            <i key={i} />
          ))}
        </span>
        <span>
          <small>في المخزون</small>
          <b>
            <span className="m">3</span> كراتين و<span className="m">5</span> قطع
          </b>
          <small>
            = <span className="m">77</span> قطعة
          </small>
        </span>
      </div>
      <div className="s-list">
        <div className="s-li">
          <span>عدد القطع في الكرتونة</span>
          <b className="m">24</b>
        </div>
        <div className="s-li">
          <span>سعر القطعة</span>
          <b className="m">₪2.00</b>
        </div>
        <div className="s-li">
          <span>سعر الكرتونة</span>
          <b className="m">₪42.00</b>
        </div>
        <div className="s-li">
          <span>الحد الأدنى</span>
          <b className="m">24</b>
        </div>
      </div>
      <p className="s-label">استلام بضاعة · مورد الحلويات</p>
      <div className="s-li s-recv">
        <span>
          +<span className="m">3</span> كراتين
        </span>
        <b className="m">₪126.00</b>
      </div>
      <TabBar on="products" />
    </div>
  );
}

function ScreenStatement() {
  return (
    <div className="scr s-stmt">
      <AppBar title="أبو محمد" back />
      <div className="s-total debt">
        <small>عليه</small>
        <b className="m">₪164.50</b>
        <span className="s-rule" />
      </div>
      <div className="s-list">
        {[
          ["فاتورة", "#1042", "+44.50"],
          ["دفعة نقداً", null, "−30.00"],
          ["فاتورة", "#1017", "+150.00"],
        ].map(([t, n, v]) => (
          <div key={v} className="s-li">
            <span>
              {t} {n ? <span className="m">{n}</span> : null}
            </span>
            <b className={`m${v.startsWith("−") ? " paid" : ""}`}>{v}</b>
          </div>
        ))}
      </div>
      <span className="s-btn wa">
        <Icon name="phone" size={15} strokeWidth={2} />
        إرسال الكشف على واتساب
      </span>
      <div className="s-bubble">
        <b>كشف حساب · بقالة النور</b>
        <small>
          الرصيد عليك <span className="m">₪164.50</span>. التفاصيل في الرابط.
        </small>
      </div>
    </div>
  );
}

/* ---------- a day in the shop ---------- */

const DAY = [
  {
    clock: "07:30",
    title: "قبل أن تفتح المحل",
    text: "يصلك ملخص الصباح على الجوال: مبيعات أمس، والديون المستحقة اليوم، وما قارب على النفاد.",
    screen: <ScreenHome notice />,
  },
  {
    clock: "09:10",
    title: "امسح المنتج، والسعر محسوب",
    text: "كاميرا الجوال تقرأ الباركود. مسح الصنف نفسه مرة ثانية يزيد الكمية، وباركود غير معروف يفتح استلام البضاعة لتضيفه.",
    screen: <ScreenScan />,
  },
  {
    clock: "10:45",
    title: "بالكيلو، حتى الغرام",
    text: "للوز والبهارات والقهوة: تكتب الوزن، ويحسب حسبة السعر من سعر الكيلو.",
    screen: <ScreenWeigh />,
  },
  {
    clock: "12:20",
    title: "يدفع جزءاً، والباقي دين باسمه",
    text: "تختار الزبون والحساب الذي دخله المال. لكل زبون سقف دين لا يتخطاه الموظف.",
    screen: <ScreenPay />,
  },
  {
    clock: "16:00",
    title: "انقطع الإنترنت؟ البيع مستمر",
    text: "الفواتير والدفعات تُحفظ على الهاتف، وتُرسل وحدها عند عودة الاتصال.",
    screen: <ScreenOffline />,
  },
  {
    clock: "18:30",
    title: "بالقطعة وبالكرتونة",
    text: "تستلم البضاعة بالكرتونة وتبيع بالقطعة. المخزون يظهر كراتين وقطعاً، وينقص مع كل بيع.",
    screen: <ScreenStock />,
  },
  {
    clock: "21:00",
    title: "كشف الحساب على واتساب",
    text: "قبل الإغلاق، ترسل للزبون كشف دينه برسالة جاهزة، وأنت من يضغط «إرسال».",
    screen: <ScreenStatement />,
  },
];

function DayTour() {
  const [active, setActive] = useState(0);
  const list = useRef(null);

  // The chapter crossing the middle of the viewport drives the pinned phone. Without
  // IntersectionObserver the first screen stays and every chapter keeps its own phone.
  useEffect(() => {
    const el = list.current;
    if (!el || !("IntersectionObserver" in window)) return undefined;
    const io = new IntersectionObserver(
      (entries) =>
        entries.forEach((e) => {
          if (e.isIntersecting) setActive(Number(e.target.dataset.i));
        }),
      { rootMargin: "-45% 0px -45% 0px" },
    );
    el.querySelectorAll("[data-i]").forEach((n) => io.observe(n));
    return () => io.disconnect();
  }, []);

  return (
    <section id="day" className="tour" aria-labelledby="day-t">
      <div className="lp-wrap">
        <header className="tour-head">
          <h2 id="day-t">يوم كامل في المحل، على جوال واحد</h2>
          <p className="lp-text">من ملخص الصباح إلى كشف الحساب قبل الإغلاق. هكذا يبدو حسبة داخل الجوال.</p>
        </header>
        <div className="tour-grid">
          <ol className="tour-list" ref={list}>
            {DAY.map((d, i) => (
              <li key={d.clock} data-i={i} className={`tour-ch${i === active ? " on" : ""}`}>
                <span className="tour-clock m">{d.clock}</span>
                <h3>{d.title}</h3>
                <p>{d.text}</p>
                <div className="tour-inline" aria-hidden="true">
                  <Phone clock={d.clock} className={i === active ? "on" : undefined}>
                    {d.screen}
                  </Phone>
                </div>
              </li>
            ))}
          </ol>
          <div className="tour-stage" aria-hidden="true">
            <div className="tour-pin">
              <Phone clock={DAY[active].clock} className="big">
                {DAY.map((d, i) => (
                  <div key={d.clock} className={`tour-layer${i === active ? " on" : ""}`}>
                    {d.screen}
                  </div>
                ))}
              </Phone>
              <div className="tour-dial">
                {DAY.map((d, i) => (
                  <i key={d.clock} className={i === active ? "on" : i < active ? "past" : undefined} />
                ))}
              </div>
            </div>
          </div>
        </div>
        <p className="lp-fineprint">الشاشات توضيحية ببيانات تجريبية.</p>
      </div>
    </section>
  );
}

const FAQ = [
  ["ماذا يحدث إن انقطع الإنترنت؟", "يستمر البيع. الفواتير والدفعات تُحفظ على الهاتف، وتُرسل وحدها عند عودة الاتصال، ولا يُسجَّل البيع مرتين. إضافة صنف جديد وتعديل بياناته يحتاجان اتصالاً."],
  ["أبيع بالكيلو وبالقطعة وبالكرتونة، هل يناسبني؟", "نعم. لكل صنف وحدته: قطعة أو كيلو. أصناف الكيلو تفتح شاشة الوزن حتى الغرام، وأصناف القطعة يمكن أن تكون لها كرتونة بعدد قطع وسعر خاص بها."],
  ["أقدر أجرب قبل ما أسجل؟", "نعم. في التطبيق محل تجريبي فيه أصناف وزبائن وفواتير جاهزة، بلا تسجيل. وعند إنشاء متجرك تبدأ بفترة تجربة مجانية."],
  ["ماذا لو أخطأ الموظف في فاتورة؟", "لا تُعدَّل الفاتورة بعد حفظها. يلغيها المالك أو المدير مع كتابة السبب، فيعود المخزون ويُلغى الدين المرتبط، وتبقى في السجل بحالة «ملغاة»."],
  ["من يرى بيانات متجري؟", "أنت وموظفوك فقط. كل متجر يرى بياناته وحده، والعمليات المالية مسجّلة باسم من قام بها."],
  ["هل أحتاج أجهزة خاصة؟", "لا. البيع من جوال أندرويد يقرأ الباركود بكاميرته، والإدارة من متصفح أي حاسوب."],
];

/** The public landing page (Arabic only). */
export default function Landing() {
  const [scrolled, setScrolled] = useState(false);
  // A stored session swaps «sign in / create a store» for the dashboard. An expired token is
  // caught by the dashboard's first call (401 → /login?expired=1), so it is not checked here.
  const [signedIn] = useState(() => Boolean(session.token()));
  const storeName = signedIn ? session.user()?.store?.name : null;

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 24);
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => window.removeEventListener("scroll", onScroll);
  }, []);

  return (
    <div className="lp">
      <a href="#main" className="skip-link">
        تخطَّ إلى المحتوى
      </a>
      <header className={scrolled ? "lp-head scrolled" : "lp-head"}>
        <div className="lp-wrap lp-head-row">
          <Link to="/" className="lp-brand" aria-label="حسبة — الصفحة الرئيسية">
            <HisbahLogo size={32} />
          </Link>
          <nav className="lp-nav" aria-label="أقسام الصفحة">
            {NAV.map(([href, label]) => (
              <a key={href} href={href}>
                {label}
              </a>
            ))}
          </nav>
          <div className="lp-head-actions">
            {signedIn ? (
              <Link to="/dashboard" className="lp-btn brass">
                لوحة التحكم
              </Link>
            ) : (
              <>
                <Link to="/login" className="lp-btn ghost">
                  تسجيل الدخول
                </Link>
                <Link to="/join" className="lp-btn brass">
                  أنشئ متجرك
                </Link>
              </>
            )}
          </div>
        </div>
      </header>

      <main id="main">
        <section className="hero" aria-labelledby="hero-t">
          <div className="lp-wrap hero-grid">
            <div className="hero-copy">
              <h1 id="hero-t">
                دفتر متجرك،
                <br />
                في جيبك
              </h1>
              <p className="hero-lede">
                حسبة تطبيق للبقالات والمحامص ومحلات البهارات: تبيع بالباركود وبالوزن، تسجّل الدين باسم الزبون، ويبقى المخزون محسوباً. حتى لو انقطع الإنترنت.
              </p>
              <div className="hero-actions">
                {signedIn ? (
                  <Link to="/dashboard" className="lp-btn brass big">
                    <span>
                      افتح لوحة التحكم
                      {storeName ? <small> · {storeName}</small> : null}
                    </span>
                  </Link>
                ) : (
                  <Link to="/join" className="lp-btn brass big">
                    أنشئ متجرك
                  </Link>
                )}
                <AppDownloadButton className="lp-btn ghost big" />
              </div>
              <dl className="hero-facts">
                <div>
                  <dt>البيع</dt>
                  <dd>بالباركود وبالكيلو</dd>
                </div>
                <div>
                  <dt>بدون إنترنت</dt>
                  <dd>يُحفظ ويُرسل لاحقاً</dd>
                </div>
                <div>
                  <dt>الجوال</dt>
                  <dd>
                    أندرويد <AppVersion />
                  </dd>
                </div>
              </dl>
            </div>
            <div className="hero-stage" aria-hidden="true">
              <Phone clock="07:30" className="big hero-ph">
                <ScreenHome />
              </Phone>
              <span className="hero-tag t1">
                <Icon name="barcode" size={16} strokeWidth={2.2} />
                <span className="m">₪6.50</span>
              </span>
              <span className="hero-tag t2">
                <Icon name="scale" size={16} strokeWidth={2.2} />
                <span className="m">0.750</span> كغ
              </span>
              <span className="hero-tag t3">
                أبو محمد · <span className="m">₪44.50</span>
              </span>
            </div>
          </div>
        </section>

        <DayTour />

        <section id="dashboard" className="desk" aria-labelledby="desk-t">
          <div className="lp-wrap desk-grid">
            <div>
              <h2 id="desk-t">ومتجرك كله على الحاسوب</h2>
              <p className="lp-text">كل ما يُباع من الجوال يصل إلى لوحة الإدارة: المبيعات، والديون، والموردون، والمخزون وقيمته. من متصفح أي حاسوب، باسم المالك وحده.</p>
              <ul className="desk-points">
                <li>دعوة الموظفين بصلاحيات: مالك، مدير، موظف</li>
                <li>المشتريات والمرتجعات وطباعة الفواتير</li>
                <li>قيمة المخزون وما قارب على النفاد</li>
              </ul>
              <Link to={signedIn ? "/dashboard" : "/join"} className="lp-btn ink big">
                {signedIn ? "افتح لوحة التحكم" : "أنشئ متجرك"}
              </Link>
            </div>
            <div className="win" aria-hidden="true">
              <div className="win-bar">
                <i />
                <i />
                <i />
                <span>لوحة إدارة حسبة</span>
              </div>
              <div className="win-body">
                <div className="win-side">
                  {["الرئيسية", "المبيعات", "الزبائن", "المخزون", "الموردون"].map((t, i) => (
                    <span key={t} className={i === 0 ? "on" : undefined}>
                      {t}
                    </span>
                  ))}
                </div>
                <div className="win-main">
                  <div className="win-tiles">
                    <div>
                      <small>مبيعات الشهر</small>
                      <b className="m">₪18,420</b>
                    </div>
                    <div>
                      <small>ديون مستحقة</small>
                      <b className="m debt">₪2,140</b>
                    </div>
                    <div>
                      <small>قيمة المخزون</small>
                      <b className="m">₪9,860</b>
                    </div>
                  </div>
                  <div className="win-chart">
                    {[38, 52, 47, 64, 58, 80, 72, 90, 66, 84, 77, 96].map((h, i) => (
                      <i key={i} style={{ height: `${h}%` }} />
                    ))}
                  </div>
                </div>
              </div>
            </div>
          </div>
        </section>

        <AppDownloadSection />

        <section id="faq" className="faq" aria-labelledby="faq-t">
          <div className="lp-wrap narrow">
            <h2 id="faq-t">أسئلة أصحاب المحلات</h2>
            <div className="faq-list">
              {FAQ.map(([q, a], i) => (
                <details key={q} name="faq" open={i === 0}>
                  <summary>
                    <span>{q}</span>
                    <span className="faq-ic" aria-hidden="true">
                      <Icon name="plus" size={16} strokeWidth={2.4} />
                    </span>
                  </summary>
                  <p>{a}</p>
                </details>
              ))}
            </div>
          </div>
        </section>

        <section className="close" aria-labelledby="close-t">
          <div className="lp-wrap close-inner">
            <HisbahMark size={56} className="close-mark" />
            <h2 id="close-t">افتح الدفتر الجديد اليوم</h2>
            <p className="lp-text">
              {signedIn ? "تابع مبيعات اليوم والديون والمخزون من لوحة التحكم." : "أنشئ المتجر، وأضف أول صنف، وسجّل أول بيع من الجوال."}
            </p>
            <div className="hero-actions center">
              {signedIn ? (
                <Link to="/dashboard" className="lp-btn brass big">
                  افتح لوحة التحكم
                </Link>
              ) : (
                <>
                  <Link to="/join" className="lp-btn brass big">
                    أنشئ متجرك
                  </Link>
                  <Link to="/login" className="lp-btn ghost big">
                    تسجيل الدخول
                  </Link>
                </>
              )}
            </div>
          </div>
        </section>
      </main>

      <footer className="lp-foot">
        <div className="lp-wrap">
          <div className="lp-foot-grid">
            <div className="lp-foot-brand">
              <HisbahLogo size={32} />
              <p>البيع والدين والمخزون لمتجرك، بالعربية وبالأرقام كما تقرؤها على الميزان.</p>
            </div>
            <nav aria-label="حسبة">
              <h3>حسبة</h3>
              <a href="#day">جولة في التطبيق</a>
              <a href="#dashboard">لوحة الإدارة</a>
              <a href="#faq">الأسئلة</a>
            </nav>
            <nav aria-label="حسابك">
              <h3>حسابك</h3>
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
              <h3>قانوني</h3>
              <Link to="/privacy">سياسة الخصوصية</Link>
              <Link to="/terms">شروط الاستخدام</Link>
              <Link to="/delete-account">حذف الحساب</Link>
            </nav>
          </div>
          <div className="lp-foot-bottom">
            <span>
              © <span className="m">2026</span> حسبة. جميع الحقوق محفوظة.
            </span>
            <span>دفتر متجرك، في جيبك</span>
          </div>
        </div>
      </footer>
    </div>
  );
}
