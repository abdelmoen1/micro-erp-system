import { useState } from "react";
import HaseebMascot from "../components/HaseebMascot";
import { HASEEB_STATES } from "../components/haseebStates";

/**
 * Character sheet for «حسيب» (development only, /design/haseeb): the four states side by side, the
 * palette in its proportions, and a live player to watch the transitions between states.
 */
const STATES = {
  idle: { title: "هادئ", note: "ابتسامة، رمشة كل 4 ثوانٍ، طفو خفيف" },
  bored: { title: "بستنّى", note: "جفون نص مسكّرة، نظرة جانبية، إيده تحت الملصق" },
  thinking: { title: "عم يفكّر", note: "عيونه لفوق والقفل النحاسي بينبض" },
  talking: { title: "عم يحكي", note: "عيون مبتسمة، تمّه بيحكي، وبيسلّم" },
};

const PALETTE = [
  { name: "عاجي", hex: "#FAFAF7", share: 70 },
  { name: "كحلي", hex: "#0F172A", share: 20 },
  { name: "فيروزي", hex: "#0D9488", share: 8 },
  { name: "نحاسي", hex: "#B45309", share: 2 },
];

export default function HaseebSheet() {
  const [live, setLive] = useState("idle");
  return (
    <main className="haseeb-sheet" dir="rtl">
      <header className="haseeb-sheet-head">
        <div>
          <h1>حسيب</h1>
          <p>
            دفتر الدكان صار بيحكي: غلاف كحلي ووجهه على الملصق، كعب فيروزي على اليمين، قفل نحاسي، وخط
            المجموع على الغلاف.
          </p>
        </div>
        <div className="haseeb-sheet-palette" aria-label="الألوان">
          <div className="haseeb-sheet-bar">
            {PALETTE.map((c) => (
              <span key={c.hex} style={{ background: c.hex, flexGrow: c.share }} title={`${c.name} ${c.share}%`} />
            ))}
          </div>
          <ul>
            {PALETTE.map((c) => (
              <li key={c.hex}>
                <i style={{ background: c.hex }} />
                {c.name} <bdi>{c.hex}</bdi> <b><bdi>{c.share}%</bdi></b>
              </li>
            ))}
          </ul>
        </div>
      </header>

      <section className="haseeb-sheet-grid">
        {HASEEB_STATES.map((state, i) => (
          <figure key={state}>
            <HaseebMascot state={state} size={170} />
            <figcaption>
              <span className="haseeb-sheet-num">{i + 1}</span>
              <strong>{STATES[state].title}</strong>
              <code>{state}</code>
              <small>{STATES[state].note}</small>
            </figcaption>
          </figure>
        ))}
      </section>

      <section className="haseeb-sheet-live">
        <HaseebMascot state={live} size={130} />
        <div>
          <h2>جرّب الانتقال بين الحالات</h2>
          <div className="haseeb-sheet-buttons" role="group" aria-label="حالة حسيب">
            {HASEEB_STATES.map((state) => (
              <button key={state} type="button" aria-pressed={live === state} onClick={() => setLive(state)}>
                {STATES[state].title}
              </button>
            ))}
          </div>
        </div>
      </section>
    </main>
  );
}
