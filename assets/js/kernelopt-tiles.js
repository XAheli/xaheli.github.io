(() => {
  const select = document.getElementById("ko-shape");
  if (!select) return;
  const format = new Intl.NumberFormat("en-US");
  const write = (name, n) => {
    document.getElementById("ko-" + name).textContent = format.format(n);
  };
  function update() {
    const [m, n] = select.value.split("x").map(Number);
    const chart = document.getElementById("ko-matrix");
    chart.style.setProperty("--m", (m / 512) * 100 + "%");
    chart.style.setProperty("--n", (n / 512) * 100 + "%");
    write("programs", (1024 / m) * (8192 / n));
    write("perthread", (m * n) / 128);
    write("x", 8192 / n);
    write("w", 1024 / m);
  }
  select.disabled = false;
  select.addEventListener("change", update);
  update();
})();
