import { useDeferredValue, useRef, useState } from "react";
import { Link, useParams } from "react-router-dom";
import Icon from "../components/Icon";
import { AccessBadge } from "../components/platform";
import { Crumbs, DataTable, Dialog, EmptyState, ErrorBanner, ErrorState, Field, MoneyText, PageHeader, Pager, QtyText, StatusBadge } from "../components/ui";
import { dateOnly } from "../lib/format";
import { stockState } from "../lib/domain";
import { useAddFlavour, useAdminCatalog, useAdminProducts, useCatalogImage, useCatalogItem, useRemoveFlavour, useRenameCatalogItem } from "../services/admin";
import { shrinkImage } from "../lib/image";

// Each row is one store's own product: its name, price, cost and stock. Rows are never added
// together across stores; a shared barcode only links them (the catalog page lists them side by side).

const storeCell = (p) => (
  <>
    <Link className="row-link" to={`/admin/stores/${p.store.id}`}>
      {p.store.name}
    </Link>
    <span className="cell-sub">{p.store.address || p.store.area || "لا عنوان"}</span>
  </>
);

const numbers = [
  { key: "price", label: "سعر البيع", numeric: true, render: (p) => <MoneyText value={p.selling_price} /> },
  { key: "cost", label: "سعر الشراء", numeric: true, render: (p) => (p.cost_price ? <MoneyText value={p.cost_price} /> : <span className="cell-sub">—</span>) },
  { key: "stock", label: "المخزون", numeric: true, render: (p) => <QtyText value={p.current_stock} unit={p.unit} /> },
  { key: "status", label: "الحالة", render: (p) => (p.status === "inactive" ? <StatusBadge status="inactive" label="معطّل" /> : <StatusBadge status={stockState(p)} />) },
];

/** Platform owner · product rows across stores, searchable by product and by store. */
export default function AdminProducts() {
  const [search, setSearch] = useState("");
  const [store, setStore] = useState("");
  const [pageNo, setPageNo] = useState(1);
  const productQuery = useDeferredValue(search.trim());
  const storeQuery = useDeferredValue(store.trim());
  const list = useAdminProducts({ search: productQuery, store: storeQuery, page: pageNo, per_page: 25 });

  const columns = [
    {
      key: "name",
      label: "المنتج",
      render: (p) => (
        <>
          <b style={{ fontWeight: 600 }}>{p.name}</b>
          <span className="cell-sub">
            {p.barcode ? <span className="m">{p.barcode}</span> : "بلا باركود"}
            {p.catalog_product ? (
              <>
                {" "}
                <Link to={`/admin/catalog/${p.catalog_product.id}`}>كل المتاجر</Link>
              </>
            ) : null}
          </span>
        </>
      ),
    },
    { key: "store", label: "المتجر والموقع", render: storeCell },
    ...numbers,
  ];

  return (
    <>
      <PageHeader title="المنتجات في المتاجر" sub={list.data?.meta ? `${list.data.meta.total} منتجاً في كل المتاجر` : " "} />
      <div className="toolbar">
        <label className="search grow">
          <span className="sr-only">بحث بالمنتج</span>
          <Icon name="search" size={18} />
          <input
            className="fld"
            type="search"
            placeholder="اسم المنتج أو الباركود"
            value={search}
            onChange={(e) => {
              setSearch(e.target.value);
              setPageNo(1);
            }}
          />
        </label>
        <label className="search grow">
          <span className="sr-only">بحث بالمتجر</span>
          <Icon name="shop" size={18} />
          <input
            className="fld"
            type="search"
            placeholder="اسم المتجر أو عنوانه"
            value={store}
            onChange={(e) => {
              setStore(e.target.value);
              setPageNo(1);
            }}
          />
        </label>
      </div>
      <DataTable
        query={list}
        rows={list.data?.data ?? []}
        columns={columns}
        caption="المنتجات في كل المتاجر"
        minWidth={900}
        empty={
          productQuery || storeQuery ? (
            <EmptyState icon="search" title="لا منتجات تطابق هذا البحث" text="جرّب جزءاً من الاسم، أو الباركود كاملاً." />
          ) : (
            <EmptyState icon="products" title="لم تُضف المتاجر أي منتج بعد" />
          )
        }
      />
      <Pager meta={list.data?.meta} onPage={setPageNo} />
      <p className="data-note">كل صف منتج متجر واحد بسعره وتكلفته ومخزونه. لا تُجمع الأسعار ولا الكميات بين المتاجر.</p>
    </>
  );
}

const storesLabel = (n) => (n === 1 ? "متجر واحد" : n === 2 ? "متجران" : `${n} متاجر`);

/** "7.25 – 9.50", or one price when every store charges the same. */
function PriceRange({ min, max }) {
  if (min == null) return <span className="cell-sub">لا يُباع الآن</span>;
  if (min === max) return <MoneyText value={min} />;
  return (
    <span className="price-range">
      <MoneyText value={min} /> – <MoneyText value={max} />
    </span>
  );
}

/** Platform owner · the shared catalog: each barcode once, how many stores carry it and at what prices. */
export function AdminCatalog() {
  const [search, setSearch] = useState("");
  const [pageNo, setPageNo] = useState(1);
  const query = useDeferredValue(search.trim());
  const list = useAdminCatalog({ search: query, page: pageNo, per_page: 25 });

  return (
    <>
      <PageHeader title="الكتالوج المشترك" sub={list.data?.meta ? `${list.data.meta.total} باركوداً مسجّلاً، الأكثر انتشاراً أولاً` : " "} />
      <div className="toolbar">
        <label className="search grow">
          <span className="sr-only">بحث في الكتالوج</span>
          <Icon name="search" size={18} />
          <input
            className="fld"
            type="search"
            placeholder="اسم المنتج أو الباركود"
            value={search}
            onChange={(e) => {
              setSearch(e.target.value);
              setPageNo(1);
            }}
          />
        </label>
      </div>
      <DataTable
        query={list}
        rows={list.data?.data ?? []}
        caption="الكتالوج المشترك"
        minWidth={720}
        empty={
          query ? (
            <EmptyState icon="search" title={`لا باركود يطابق «${query}»`} text="جرّب جزءاً من الاسم، أو الباركود كاملاً." />
          ) : (
            <EmptyState icon="barcode" title="لم يُسجَّل أي باركود عالمي بعد" text="يظهر هنا كل باركود يضيفه متجر لأول مرة." />
          )
        }
        columns={[
          {
            key: "name",
            label: "المنتج",
            render: (c) => (
              <span style={{ display: "flex", gap: 10, alignItems: "center" }}>
                <ProductPhoto url={c.image_url} size={40} />
                <span>
                  <Link className="row-link" to={`/admin/catalog/${c.id}`}>
                    {c.name}
                  </Link>
                  <span className="cell-sub m">{c.barcode}</span>
                  {c.flavours_count > 0 ? <span className="cell-sub">ومعه {flavoursLabel(c.flavours_count)}</span> : null}
                </span>
              </span>
            ),
          },
          {
            key: "stores",
            label: "المتاجر",
            numeric: true,
            render: (c) => (
              <>
                <span className="m">{c.stores_count}</span>
                {c.active_stores_count !== c.stores_count ? (
                  <span className="cell-sub">{c.active_stores_count === 0 ? "لا يبيعه أحد الآن" : `${c.active_stores_count} تبيعه الآن`}</span>
                ) : null}
              </>
            ),
          },
          { key: "price", label: "سعر البيع في المتاجر", numeric: true, render: (c) => <PriceRange min={c.price_min} max={c.price_max} /> },
        ]}
      />
      <Pager meta={list.data?.meta} onPage={setPageNo} />
      <p className="data-note">نطاق السعر من المتاجر التي تبيع المنتج الآن فقط. لكل متجر سعره ومخزونه؛ افتح المنتج لترى المتاجر جنباً إلى جنب.</p>
    </>
  );
}

/** A shared item's photo, or a quiet barcode mark where it has none. */
function ProductPhoto({ url, size }) {
  const box = { width: size, height: size, borderRadius: 10, flex: "none", border: "1px solid var(--border)", background: "var(--raised)" };
  return url ? (
    <img src={url} alt="" width={size} height={size} loading="lazy" style={{ ...box, objectFit: "contain" }} />
  ) : (
    <span aria-hidden="true" style={{ ...box, display: "grid", placeItems: "center", color: "var(--ink-muted)" }}>
      <Icon name="barcode" size={Math.round(size * 0.45)} />
    </span>
  );
}

/**
 * The name and photo every store's app shows for this barcode. The photo is shrunk here before it
 * is sent (about 512 px, a few tens of KB). A rename can also follow in the stores that still use
 * the old name; a store that named the product itself keeps its name.
 */
function CatalogIdentity({ item }) {
  const [renaming, setRenaming] = useState(false);
  const [preparing, setPreparing] = useState(false);
  const [prepError, setPrepError] = useState(null);
  const image = useCatalogImage();
  const picker = useRef(null);

  const pick = async (event) => {
    const file = event.target.files?.[0];
    event.target.value = "";
    if (!file) return;
    setPrepError(null);
    setPreparing(true);
    try {
      image.mutate({ id: item.id, file: await shrinkImage(file) });
    } catch {
      setPrepError("هذا الملف ليس صورة نقدر نفتحها. جرّب JPG أو PNG.");
    } finally {
      setPreparing(false);
    }
  };

  const busy = preparing || image.isPending;
  return (
    <section className="card panel" style={{ display: "flex", gap: 16, alignItems: "center", flexWrap: "wrap" }} aria-label="الاسم والصورة في التطبيق">
      <ProductPhoto url={item.image_url} size={96} />
      <div style={{ flex: "1 1 240px", display: "grid", gap: 6 }}>
        <b style={{ fontSize: 16 }}>{item.name}</b>
        <span className="field-hint">هذا الاسم والصورة بيظهروا بالتطبيق عند كل متجر عنده هذا الباركود.</span>
        <div style={{ display: "flex", gap: 8, flexWrap: "wrap" }}>
          <button type="button" className="btn btn-s btn-sm" onClick={() => setRenaming(true)}>
            <Icon name="edit" size={16} /> تعديل الاسم
          </button>
          <button type="button" className="btn btn-s btn-sm" disabled={busy} onClick={() => picker.current?.click()}>
            {busy ? "جارٍ رفع الصورة…" : item.image_url ? "تغيير الصورة" : "إضافة صورة"}
          </button>
          {item.image_url ? (
            <button type="button" className="btn btn-t danger btn-sm" disabled={busy} onClick={() => image.mutate({ id: item.id, remove: true })}>
              حذف الصورة
            </button>
          ) : null}
          <input ref={picker} type="file" accept="image/*" hidden onChange={pick} />
        </div>
        {prepError ? (
          <p role="alert" className="field-error" style={{ margin: 0 }}>
            {prepError}
          </p>
        ) : null}
        <ErrorBanner error={image.error} />
      </div>
      {renaming ? <RenameDialog item={item} onClose={() => setRenaming(false)} /> : null}
    </section>
  );
}

const flavoursLabel = (n) => (n === 1 ? "طعم واحد" : n === 2 ? "طعمين" : n <= 10 ? `${n} أطعم` : `${n} طعم`);

/**
 * Flavours: the other barcodes every shop sells as this same product (one price, one stock), e.g.
 * Pringles onion and paprika, or Zahiman dark and classic. A shop that already sells a flavour as a
 * product of its own keeps it; nothing a shop set up is merged.
 */
function CatalogFlavours({ item }) {
  const [barcode, setBarcode] = useState("");
  const [done, setDone] = useState(null);
  const add = useAddFlavour();
  const remove = useRemoveFlavour();
  const main = item.flavour_of;

  if (main) {
    return (
      <section className="card panel" aria-label="الطعم ومجموعته" style={{ display: "flex", gap: 12, alignItems: "center", flexWrap: "wrap" }}>
        <span style={{ flex: "1 1 260px" }}>
          هذا طعم من{" "}
          <Link className="row-link" to={`/admin/catalog/${main.id}`}>
            {main.name}
          </Link>
          ، وبيتسجّل معه كصنف واحد بكل المتاجر.
        </span>
        <button type="button" className="btn btn-t danger btn-sm" disabled={remove.isPending} onClick={() => remove.mutate({ id: main.id, flavourId: item.id })}>
          {remove.isPending ? "جارٍ الفصل…" : "افصله عن المجموعة"}
        </button>
        <ErrorBanner error={remove.error} />
      </section>
    );
  }

  const flavours = item.flavours ?? [];
  const code = barcode.trim();
  const submit = (event) => {
    event.preventDefault();
    if (!code) return;
    setDone(null);
    add.mutate(
      { id: item.id, barcode: code },
      {
        onSuccess: (r) => {
          setBarcode("");
          setDone(r.message);
        },
      },
    );
  };

  return (
    <section className="card panel" aria-labelledby="flavours-title" style={{ display: "grid", gap: 12 }}>
      <div style={{ display: "grid", gap: 4 }}>
        <b id="flavours-title" style={{ fontSize: 16 }}>
          الأطعم {flavours.length > 0 ? `(${flavours.length})` : null}
        </b>
        <span className="field-hint">
          باركودات تانية بتتسجّل كنفس هذا الصنف بكل المتاجر: سعر واحد ومخزون واحد. المتجر اللي بيبيع طعم كصنف لحاله بيضل زي ما هو.
        </span>
      </div>
      {flavours.length > 0 ? (
        <ul style={{ listStyle: "none", margin: 0, padding: 0, display: "grid", gap: 8 }}>
          {flavours.map((f) => (
            <li key={f.id} style={{ display: "flex", gap: 10, alignItems: "center", flexWrap: "wrap" }}>
              <ProductPhoto url={f.image_url} size={40} />
              <span style={{ flex: "1 1 200px" }}>
                <Link className="row-link" to={`/admin/catalog/${f.id}`}>
                  {f.name}
                </Link>
                <span className="cell-sub m">{f.barcode}</span>
                {f.stores_count > 0 ? <span className="cell-sub">{storesLabel(f.stores_count)} بتبيعه كصنف لحاله</span> : null}
              </span>
              <button
                type="button"
                className="btn btn-t danger btn-sm"
                disabled={remove.isPending}
                onClick={() => remove.mutate({ id: item.id, flavourId: f.id })}
                aria-label={`افصل ${f.barcode} عن المجموعة`}
              >
                افصل
              </button>
            </li>
          ))}
        </ul>
      ) : null}
      <form onSubmit={submit} style={{ display: "flex", gap: 8, alignItems: "flex-end", flexWrap: "wrap" }}>
        <Field id="flavour-barcode" label="باركود طعم تاني" error={add.error?.fieldError?.("barcode")}>
          <input
            id="flavour-barcode"
            className="fld m"
            inputMode="numeric"
            autoComplete="off"
            value={barcode}
            maxLength={64}
            onChange={(e) => setBarcode(e.target.value)}
          />
        </Field>
        <button type="submit" className="btn btn-p btn-sm" disabled={add.isPending || !code}>
          {add.isPending ? "جارٍ الإضافة…" : "أضف الطعم"}
        </button>
      </form>
      {done ? (
        <p role="status" className="field-hint" style={{ margin: 0 }}>
          {done}
        </p>
      ) : null}
      {add.error && !add.error.fieldError?.("barcode") ? <ErrorBanner error={add.error} /> : null}
      <ErrorBanner error={remove.error} />
    </section>
  );
}

function RenameDialog({ item, onClose }) {
  const [name, setName] = useState(item.name);
  const [apply, setApply] = useState(true);
  const rename = useRenameCatalogItem();
  const same = item.same_name_count ?? 0;
  const trimmed = name.trim();

  const save = (event) => {
    event.preventDefault();
    if (!trimmed) return;
    rename.mutate({ id: item.id, name: trimmed, apply_to_stores: same > 0 && apply }, { onSuccess: onClose });
  };

  return (
    <Dialog title="تعديل اسم المنتج" onClose={onClose}>
      <form onSubmit={save} style={{ display: "grid", gap: 12 }}>
        <Field id="catalog-name" label="الاسم الموحّد" error={rename.error?.fieldError?.("name")}>
          <input id="catalog-name" className="fld" value={name} maxLength={255} onChange={(e) => setName(e.target.value)} />
        </Field>
        {same > 0 ? (
          <label style={{ display: "flex", gap: 8, alignItems: "flex-start" }}>
            <input type="checkbox" checked={apply} onChange={(e) => setApply(e.target.checked)} />
            <span>
              غيّر الاسم كمان عند {storesLabel(same)} لسا مستعمل الاسم القديم
              <span className="field-hint" style={{ display: "block" }}>
                المتجر اللي سمّى الصنف بنفسه بيضل اسمه زي ما هو.
              </span>
            </span>
          </label>
        ) : (
          <p className="field-hint" style={{ margin: 0 }}>
            كل المتاجر سمّت الصنف بأسمائها؛ الاسم الجديد بيظهر للمتاجر اللي بتضيف الباركود بعد اليوم.
          </p>
        )}
        {rename.error && !rename.error.fieldError?.("name") ? <ErrorBanner error={rename.error} /> : null}
        <div className="dlg-actions">
          <button type="submit" className="btn btn-p" disabled={rename.isPending || !trimmed}>
            {rename.isPending ? "جارٍ الحفظ…" : "حفظ الاسم"}
          </button>
          <button type="button" className="btn btn-g" onClick={onClose}>
            رجوع
          </button>
        </div>
      </form>
    </Dialog>
  );
}

/** Platform owner · one shared barcode and every store that carries it, side by side, cheapest first. */
export function AdminCatalogItem() {
  const { id } = useParams();
  const item = useCatalogItem(id);

  if (item.isError) return <ErrorState error={item.error} onRetry={() => item.refetch()} />;
  const c = item.data;
  const cmp = c?.comparison;
  const spread = cmp && cmp.price_min !== cmp.price_max;

  // The comparison marks the extremes in the price column itself, where the eye already is.
  const priceCell = (p) => (
    <span className="price-cell">
      <MoneyText value={p.selling_price} />
      {spread && p.status === "active" && p.selling_price === cmp.price_min ? <span className="price-tag is-low">الأقل</span> : null}
      {spread && p.status === "active" && p.selling_price === cmp.price_max ? <span className="price-tag is-high">الأعلى</span> : null}
    </span>
  );

  return (
    <>
      <Crumbs items={[["الكتالوج المشترك", "/admin/catalog"], [c?.name ?? "…"]]} />
      <PageHeader
        title={c?.name ?? " "}
        sub={c ? `الباركود ${c.barcode}، في ${storesLabel(c.stores_count)}، أول تسجيل ${dateOnly(c.created_at)}` : " "}
      />
      {c ? <CatalogIdentity item={c} /> : null}
      {c ? <CatalogFlavours item={c} /> : null}
      {cmp && cmp.active_stores_count > 1 ? (
        <p className="price-compare" role="note">
          {spread ? (
            <>
              يتراوح السعر بين <MoneyText value={cmp.price_min} /> و <MoneyText value={cmp.price_max} /> في {storesLabel(cmp.active_stores_count)} تبيعه الآن، بفارق{" "}
              <b>
                <MoneyText value={cmp.price_spread} />
              </b>
              .
            </>
          ) : (
            <>
              السعر نفسه <MoneyText value={cmp.price_min} /> في {storesLabel(cmp.active_stores_count)} تبيعه الآن.
            </>
          )}
        </p>
      ) : null}
      <DataTable
        query={item}
        rows={c?.offers ?? []}
        caption={`المتاجر التي تبيع ${c?.name ?? ""}`}
        minWidth={900}
        empty={<EmptyState icon="shop" title="لا متجر يبيع هذا المنتج الآن" />}
        columns={[
          { key: "store", label: "المتجر والموقع", render: storeCell },
          { key: "access", label: "الحساب", render: (p) => <AccessBadge status={p.store.status} /> },
          { key: "name", label: "الاسم في المتجر", render: (p) => p.name },
          { ...numbers[0], render: priceCell },
          ...numbers.slice(1),
        ]}
      />
      <p className="data-note">الاسم الموحّد للباركود من أول متجر سجّله؛ كل متجر يحتفظ باسمه وسعره ومخزونه، ولا تُجمع الكميات بين المتاجر.</p>
    </>
  );
}
