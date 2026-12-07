// Gera config.js a partir das variáveis de ambiente (.env local ou painel da hospedagem).
// Uso: node build.js   (na hospedagem, use como "Build Command")
const fs = require("fs");
if (fs.existsSync(".env")) {
  fs.readFileSync(".env", "utf8").split(/\r?\n/).forEach((l) => {
    const m = l.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*)\s*$/);
    if (m && !process.env[m[1]]) process.env[m[1]] = m[2].replace(/^["']|["']$/g, "");
  });
}
const url = process.env.SUPABASE_URL || "";
const key = process.env.SUPABASE_ANON_KEY || "";
if (!url || !key) console.warn("Aviso: SUPABASE_URL ou SUPABASE_ANON_KEY não definidos.");
fs.writeFileSync(
  "config.js",
  "window.INOVIS_CONFIG=" + JSON.stringify({ SUPABASE_URL: url, SUPABASE_ANON_KEY: key }) + ";\n"
);
console.log("config.js gerado.");
