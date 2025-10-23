import createError from "http-errors";

export const notFoundHandler = (req, res, next) => {
  next(createError(404, `Rota ${req.originalUrl} não encontrada`));
};

export const errorHandler = (err, req, res, next) => {
  const status = err.status || 500;
  const message = err.message || "Erro interno do servidor";
  if (status >= 500) {
    console.error("Erro inesperado", err);
  }
  res.status(status).json({
    error: message,
    details: err.details || undefined,
  });
};

export default errorHandler;
