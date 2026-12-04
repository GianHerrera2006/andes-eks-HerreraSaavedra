const $ = (id) => document.getElementById(id);

async function load() {
  try {
    const r = await fetch('/api/products');
    const d = await r.json();
    $('ver').textContent = d.version ? `(API v${d.version})` : '';
    $('list').innerHTML = d.products.length
      ? d.products.map(p => `<li>#${p.id} · ${p.name} — S/ ${Number(p.price).toFixed(2)}</li>`).join('')
      : '<li>Aún no hay productos</li>';
  } catch (e) {
    $('list').innerHTML = '<li>No se pudo cargar el catálogo</li>';
  }
}

$('add').addEventListener('click', async () => {
  const name = $('name').value.trim();
  const price = $('price').value;
  if (!name || !price) { $('msg').textContent = 'Completa nombre y precio'; return; }
  const r = await fetch('/api/products', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ name, price })
  });
  $('msg').textContent = r.ok ? '✅ Producto guardado' : '❌ Error al guardar';
  if (r.ok) { $('name').value = ''; $('price').value = ''; load(); }
});

load();
