import { useEffect, useId, useState } from "react";
import { useParams } from "react-router-dom";
import { useQuery } from "@tanstack/react-query";
import { HisbahMark } from "../components/HisbahLogo";
import Icon from "../components/Icon";
import { dateOnly, dateTime, isPositiveAmount, milliOf, shekel } from "../lib/format";
import { getPublicStatement } from "../services/statement";
import "../styles/statement.css";

/**
 * /s/{token} · the debt statement a shop sends its customer on WhatsApp. Public and read only: the
 * shop's name, the customer's name, the total owed, then every invoice with something left on it,
 * each opening in place to its lines and totals (the shop's own invoice view, minus what is internal).
 */
export default function Statement() {
  const { token = "" } = useParams();
  const statement = useQuery({
    queryKey: ["public-statement", token],
    queryFn: () => getPublicStatement(token),
    staleTime: 60_000,
  });

  useNoIndex();
  const store = statement.data?.store?.name;
  useEffect(() => {
    document.title = store ? `كشف حساب من ${store}` : "كشف حساب";
  }, [store]);

  return (
    <div className="stm">
      <a href="#stm-main" className="skip-link">تخطَّ إلى الكشف</a>
      {statement.isPending ? (
        <Loading />
      ) : statement.isError ? (
        <Failure error={statement.error} onRetry={() => statement.refetch()} />
      ) : (
        <Sheet data={statement.data} />
      )}
      <footer className="stm-foot">
        <HisbahMark size={18} />
        <span>هذه الصفحة للاطلاع فقط ولا تقبل الدفع. لأي سؤال عن حسابك تواصل مع المحل.</span>
      </footer>
    </div>
  );
}

/** A statement must never land in a search engine or leak its link as a referrer. */
function useNoIndex() {
  useEffect(() => {
    const tags = [
      ["robots", "noindex, nofollow"],
      ["referrer", "no-referrer"],
    ].map(([name, content]) => {
      const meta = document.createElement("meta");
      meta.name = name;
      meta.content = content;
      document.head.appendChild(meta);
      return meta;
    });
    return () => tags.forEach((meta) => meta.remove());
  }, []);
}

function Sheet({ data }) {
  const invoices = data.invoices ?? [];
  const owes = isPositiveAmount(data.total_due);

  return (
    <>
      <header className="stm-band">
        <p className="stm-from">كشف حساب من</p>
        <h1 className="stm-shop">{data.store.name}</h1>
      </header>

      <main id="stm-main" className="stm-main">
        <section className="stm-total" aria-labelledby="stm-total-label">
          <p className="stm-who">{data.customer.name}</p>
          <p id="stm-total-label" className="stm-label">
            {owes ? "المبلغ المستحق عليك" : "لا يوجد عليك دين حالياً"}
          </p>
          <p className={`stm-amount m${owes ? "" : " is-clear"}`}>{shekel(data.total_due)}</p>
          <p className="stm-asof">
            حتى <span className="m">{dateTime(data.generated_at)}</span>
          </p>
        </section>

        {invoices.length > 0 ? (
          <section aria-labelledby="stm-list-title">
            <h2 id="stm-list-title" className="stm-list-title">
              {invoices.length === 1 ? "الفاتورة المفتوحة" : `الفواتير المفتوحة (${invoices.length})`}
            </h2>
            <p className="stm-hint">اضغط على الفاتورة لترى أصنافها.</p>
            <ol className="stm-list">
              {invoices.map((invoice, index) => (
                <InvoiceRow key={invoice.number ?? `debt-${index}`} invoice={invoice} />
              ))}
            </ol>
          </section>
        ) : null}
      </main>
    </>
  );
}

function InvoiceRow({ invoice }) {
  const [open, setOpen] = useState(false);
  const panelId = useId();
  const opening = invoice.kind === "opening_debt";
  const title = opening ? "دين سابق" : `فاتورة رقم ${invoice.number}`;
  const day = opening && invoice.originated_on ? invoice.originated_on : invoice.date;

  return (
    <li className={`stm-inv${open ? " is-open" : ""}`}>
      <button type="button" className="stm-inv-head" aria-expanded={open} aria-controls={panelId} onClick={() => setOpen((v) => !v)}>
        <span className="stm-inv-what">
          <span className="stm-inv-title">{title}</span>
          <span className="stm-inv-date">
            <span className="m">{dateOnly(day)}</span>
          </span>
          {invoice.due_date ? (
            <span className="stm-inv-date">
              الاستحقاق <span className="m">{dateOnly(invoice.due_date)}</span>
              {invoice.overdue ? <span className="stm-late">متأخرة</span> : null}
            </span>
          ) : null}
        </span>
        <span className="stm-inv-left">
          <span className="stm-inv-rem m">{shekel(invoice.remaining_amount)}</span>
          <span className="stm-inv-remlabel">متبقٍّ</span>
        </span>
        <Icon name="arrow" size={18} className="stm-chev" />
      </button>

      <div id={panelId} className="stm-panel" hidden={!open}>
        {opening ? (
          <p className="stm-note">دين من قبل الفواتير المسجلة، بدون أصناف.</p>
        ) : (
          <div className="stm-table-wrap">
            <table className="stm-table">
              <caption className="sr-only">أصناف {title}</caption>
              <thead>
                <tr>
                  <th scope="col">الصنف</th>
                  <th scope="col" className="n">الكمية</th>
                  <th scope="col" className="n">السعر</th>
                  <th scope="col" className="n">المجموع</th>
                </tr>
              </thead>
              <tbody>
                {invoice.items.map((item, i) => (
                  <tr key={i}>
                    <th scope="row">
                      {item.name}
                      {milliOf(item.returned_quantity) > 0 ? <span className="stm-sub">أُرجع منه <span className="m">{item.returned_quantity}</span></span> : null}
                    </th>
                    <td className="n">
                      <span className="m">{item.quantity}</span>
                      {item.unit === "kg" ? " كغ" : item.pack_size ? " كرتونة" : ""}
                      {item.pack_size ? (
                        <span className="stm-sub">
                          <span className="m">{item.base_quantity}</span> قطعة
                        </span>
                      ) : null}
                    </td>
                    <td className="n m">{shekel(item.unit_price)}</td>
                    <td className="n m stm-strong">{shekel(item.line_total)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}

        <dl className="stm-sum">
          {isPositiveAmount(invoice.discount_amount) ? (
            <>
              <Line label="المجموع" value={invoice.subtotal_amount} />
              <Line label="الخصم" value={invoice.discount_amount} minus />
            </>
          ) : null}
          <Line label={opening ? "قيمة الدين" : "إجمالي الفاتورة"} value={invoice.total_amount} />
          <Line label="المدفوع" value={invoice.paid_amount} minus />
          {isPositiveAmount(invoice.returned_amount) ? <Line label="مرتجعات" value={invoice.returned_amount} minus /> : null}
          <div className="stm-sum-total">
            <dt>المتبقي</dt>
            <dd className="m">{shekel(invoice.remaining_amount)}</dd>
          </div>
        </dl>
      </div>
    </li>
  );
}

function Line({ label, value, minus = false }) {
  return (
    <div>
      <dt>{label}</dt>
      <dd className="m">
        {minus && isPositiveAmount(value) ? "−" : ""}
        {shekel(value)}
      </dd>
    </div>
  );
}

function Loading() {
  return (
    <div aria-busy="true" aria-live="polite">
      <div className="stm-band">
        <span className="sr-only">جارٍ فتح الكشف…</span>
        <div className="stm-sk" style={{ width: 90, height: 14, opacity: 0.25 }} />
        <div className="stm-sk" style={{ width: 200, height: 28, marginTop: 10, opacity: 0.25 }} />
      </div>
      <div className="stm-main">
        <div className="stm-sk" style={{ height: 150 }} />
        <div className="stm-sk" style={{ height: 64, marginTop: 24 }} />
        <div className="stm-sk" style={{ height: 64, marginTop: 8 }} />
      </div>
    </div>
  );
}

function Failure({ error, onRetry }) {
  const invalid = error?.status === 404;
  return (
    <main id="stm-main" className="stm-main stm-fail" role="alert">
      <Icon name={invalid ? "ban" : "alert"} size={28} color="var(--ink-muted)" />
      <h1>{invalid ? "هذا الرابط لا يعمل" : "تعذّر فتح الكشف"}</h1>
      <p>
        {invalid
          ? "ربما أوقفه المحل أو أرسل رابطاً أحدث. اطلب من المحل أن يرسل لك الرابط من جديد."
          : "تحقق من الإنترنت ثم حاول مرة أخرى."}
      </p>
      {invalid ? null : (
        <button type="button" className="btn btn-p btn-sm" onClick={onRetry}>
          حاول مرة أخرى
        </button>
      )}
    </main>
  );
}
