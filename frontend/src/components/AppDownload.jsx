import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import Icon from "./Icon";
import { Dialog } from "./ui";
import { session } from "../services/apiClient";

// The Android app is installed from Google Play; installed apps then keep themselves current with
// over-the-air patches. Every release is also published on GitHub (android-2.0.0_14) with a fixed
// «hisbah.apk» asset, so «تنزيل مباشر» always gets the newest build: for a phone without Google Play,
// or a shop that needs a version Play has not reached yet. The version shown beside the button is
// read from there at runtime, so a new release needs no web deploy.
const REPO = "abdelmoen1/micro-erp-system";
const PLAY_STORE = "https://play.google.com/store/apps/details?id=com.hisbah.smartshop";
const APK = `https://github.com/${REPO}/releases/latest/download/hisbah.apk`;

/** { version } of the newest published release. */
function useLatestRelease() {
  return useQuery({
    queryKey: ["latest-release"],
    staleTime: 60_000,
    retry: 1,
    queryFn: async ({ signal }) => {
      const response = await fetch(`https://api.github.com/repos/${REPO}/releases/latest`, { signal, cache: "no-store", headers: { Accept: "application/vnd.github+json" } });
      if (!response.ok) throw new Error(`HTTP ${response.status}`);
      const release = await response.json();
      // Tags look like android-1.1.0_3: version 1.1.0, build 3.
      const version = release.tag_name.replace(/^android-/, "").replace("_", "+");
      return { version };
    },
  });
}

/**
 * Google's own Arabic «احصل عليه من Google Play» badge, linking to the app's Play page (the Play Store
 * app on an Android phone). The badge is used as Google ships it, trimmed of its transparent margin.
 * Beside it, the newest APK straight from GitHub.
 */
function DownloadButton({ large = false, className = "" }) {
  return (
    <span className={`app-get ${className}`.trim()}>
      <a className={`play-badge${large ? " is-lg" : ""}`} href={PLAY_STORE} target="_blank" rel="noopener noreferrer">
        <img src="/badges/google-play-badge-ar.png" alt="احصل عليه من Google Play" width="564" height="168" />
      </a>
      <a className={`btn btn-s apk-dl${large ? " is-lg" : ""}`} href={APK} rel="noopener">
        <Icon name="download" size={18} strokeWidth={2} />
        تنزيل مباشر (APK)
      </a>
    </span>
  );
}

/** The download badge on its own (landing hero). */
export function AppDownloadButton() {
  return <DownloadButton large />;
}

/** The newest Android version («1.9.0»), or nothing while it cannot be read. */
export function AppVersion() {
  const release = useLatestRelease();
  return release.data ? <span className="m">{release.data.version.split("+")[0]}</span> : null;
}

const STEPS = [
  ["افتح Google Play", "من الزر هنا، على جوال أندرويد."],
  ["ثبّت حسبة", "اضغط «تثبيت» في صفحة التطبيق."],
  ["ادخل بنفس حسابك", "نفس رقم الجوال وكلمة المرور."],
];

function Steps() {
  return (
    <ol className="app-steps">
      {STEPS.map(([title, text], i) => (
        <li key={title}>
          <span className="app-step-n" aria-hidden="true">
            {i + 1}
          </span>
          <span>
            <b>{title}</b>
            <small>{text}</small>
          </span>
        </li>
      ))}
    </ol>
  );
}

const hiddenKey = () => `hisbah.appCard.hidden.${session.user()?.id ?? "anon"}`;

function readHidden() {
  try {
    return localStorage.getItem(hiddenKey()) !== null;
  } catch {
    return false;
  }
}

/** On the landing page: the same download and steps as the dashboard, for anyone. */
export function AppDownloadSection() {
  const release = useLatestRelease();
  return (
    <section id="app" className="lp-app" aria-labelledby="app-t" data-reveal>
      <div className="lp-wrap">
        <p className="lp-kicker">تطبيق الجوال</p>
        <h2 id="app-t">حمّل حسبة على جوالك</h2>
        <p className="lp-text">
          أندرويد{release.data ? <> <span className="m">{release.data.version.split("+")[0]}</span></> : null}. البيع والدين والمخزون من الجوال.
        </p>
        <Steps />
        <DownloadButton large />
      </div>
    </section>
  );
}

/** On the dashboard: the app, its version and how to install it. «إخفاء» folds it to one line. */
export function AppDownloadCard() {
  const release = useLatestRelease();
  const [hidden, setHidden] = useState(readHidden);
  const toggle = (hide) => {
    try {
      if (hide) localStorage.setItem(hiddenKey(), "1");
      else localStorage.removeItem(hiddenKey());
    } catch {
      // Private mode: the choice lasts until the page reloads.
    }
    setHidden(hide);
  };

  if (hidden) {
    return (
      <section className="card app-card app-card-folded" aria-label="تطبيق حسبة على الجوال">
        <Icon name="phone" size={20} strokeWidth={1.8} />
        <span>تطبيق حسبة على الجوال</span>
        <button type="button" className="btn btn-t btn-sm" onClick={() => toggle(false)}>
          إظهار
        </button>
      </section>
    );
  }

  return (
    <section className="card panel app-card" aria-labelledby="app-card-title">
      <div className="app-card-head">
        <span className="app-card-ic" aria-hidden="true">
          <Icon name="phone" size={24} strokeWidth={1.8} />
        </span>
        <span>
          <h2 id="app-card-title">تطبيق حسبة على الجوال</h2>
          <small>
            البيع بالباركود من الجوال، وكل شيء يصل هنا فوراً
            {release.data ? (
              <>
                {" · "}أندرويد <span className="m">{release.data.version.split("+")[0]}</span>
              </>
            ) : null}
          </small>
        </span>
        <button type="button" className="app-card-hide" onClick={() => toggle(true)} aria-label="إخفاء" title="إخفاء">
          <Icon name="close" size={18} />
        </button>
      </div>
      <div className="app-card-body">
        <Steps />
        <DownloadButton className="app-dl" />
      </div>
    </section>
  );
}

const seenKey = () => `hisbah.appGuide.${session.user()?.id ?? "anon"}`;

function readSeen() {
  try {
    return localStorage.getItem(seenKey()) !== null;
  } catch {
    return true;
  }
}

/** First visit to the back office: start by putting the app on the phone. Shown once per account. */
export function AppGuideDialog() {
  const [open, setOpen] = useState(() => !readSeen());
  if (!open) return null;
  const close = () => {
    try {
      localStorage.setItem(seenKey(), new Date().toISOString());
    } catch {
      // Private mode: the dialog may show again next time.
    }
    setOpen(false);
  };
  return (
    <Dialog title="ابدأ بتطبيق حسبة على جوالك" icon="phone" onClose={close}>
      <p style={{ marginTop: 0 }}>البيع اليومي بالباركود يكون من الجوال، وهذه اللوحة لمتابعة المبيعات والديون والمخزون. ثلاث خطوات:</p>
      <Steps />
      <div className="dlg-actions">
        <DownloadButton />
        <button type="button" className="btn btn-g" onClick={close}>
          لاحقاً
        </button>
      </div>
    </Dialog>
  );
}
