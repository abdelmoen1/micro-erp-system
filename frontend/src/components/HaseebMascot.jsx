import "../styles/haseeb.css";
import { HASEEB_STATES } from "./haseebStates";

/**
 * «حسيب», the assistant's character: the shop's notebook itself. A navy cover with his face on the
 * ivory label, a turquoise spine on the right (Arabic binding) with two stitches, a copper clasp, and
 * on the cover the double rule drawn under a final total (the same rule as the Hisbah mark). He floats
 * over that rule too. Flat vector, no gradients; four states that move by CSS.
 *
 * state: idle (calm smile, blinks every 4 s, floats), bored (half-closed lids, looks aside, chin on
 * hand, slow sighs), thinking (looks up, the clasp pulses), talking (smiling eyes, talks, waves).
 */
const LABELS = {
  idle: "حسيب جاهز",
  bored: "حسيب بستنّاك",
  thinking: "حسيب عم يفكّر",
  talking: "حسيب عم يحكي",
};

export default function HaseebMascot({ state = "idle", size = 160, className = "", label }) {
  const current = HASEEB_STATES.includes(state) ? state : "idle";
  return (
    <svg
      className={`haseeb haseeb--${current} ${className}`}
      width={size}
      height={size * 1.1}
      viewBox="0 0 200 220"
      role="img"
      aria-label={label ?? LABELS[current]}
    >
      <g className="haseeb-base">
        <rect x="62" y="198" width="76" height="6" rx="3" />
        <rect x="78" y="209" width="44" height="2.5" rx="1.25" />
      </g>

      <g className="haseeb-float">
        <rect className="haseeb-navy" x="68" y="168" width="18" height="18" rx="8" />
        <rect className="haseeb-navy" x="104" y="168" width="18" height="18" rx="8" />

        <g className="haseeb-head">
          {/* Spine first, so the cover's rounded edge sits over it. */}
          <rect className="haseeb-teal" x="52" y="38" width="104" height="136" rx="16" />
          <rect className="haseeb-screen" x="147" y="52" width="4" height="12" rx="2" />
          <rect className="haseeb-screen" x="147" y="148" width="4" height="12" rx="2" />
          <rect className="haseeb-navy" x="44" y="38" width="98" height="136" rx="16" />

          <rect className="haseeb-screen" x="58" y="54" width="70" height="62" rx="14" />
          <g transform="translate(93 80) scale(0.85)">
            <g className="haseeb-gaze">
              {[-18, 18].map((dx) => (
                <g key={dx} transform={`translate(${dx} 0)`}>
                  <ellipse className="haseeb-eye" rx="7" ry="9.5" />
                  <path className="haseeb-eye-smile" d="M-8 2 Q0 -8 8 2" />
                  <g className="haseeb-lid">
                    <rect x="-11" y="-14" width="22" height="13" />
                    <line x1="-9.5" y1="-1" x2="9.5" y2="-1" />
                  </g>
                </g>
              ))}
            </g>
            <path className="haseeb-mouth haseeb-mouth-smile" d="M-12 19 Q0 29 12 19" />
            <path className="haseeb-mouth haseeb-mouth-flat" d="M-7 23 H7" />
            <path className="haseeb-mouth-open" d="M-11 17 H11 Q10 31 0 31 Q-10 31 -11 17 Z" />
          </g>

          <rect className="haseeb-screen" x="66" y="132" width="54" height="5" rx="2.5" />
          <rect className="haseeb-screen" x="78" y="143" width="30" height="2.5" rx="1.25" />

          <g className="haseeb-clasp">
            <circle cx="149" cy="106" r="7.5" />
            <circle className="haseeb-clasp-ring" cx="149" cy="106" r="3.6" />
          </g>
        </g>

        <circle className="haseeb-navy haseeb-hand haseeb-hand-start" cx="36" cy="150" r="9" />
        <circle className="haseeb-navy haseeb-hand haseeb-hand-end" cx="164" cy="150" r="9" />
      </g>
    </svg>
  );
}
