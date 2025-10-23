import env from "./config/env.js";
import app from "./app.js";

const { port } = env;

app.listen(port, () => {
  console.log(`SIGF-STS API a escutar na porta ${port}`);
});
