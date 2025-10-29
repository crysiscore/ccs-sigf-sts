import { utils, writeFile } from "xlsx";

const resolveAccessor = (row, accessor) => {
  if (typeof accessor === "function") {
    return accessor(row);
  }
  if (!accessor) {
    return "";
  }
  const path = accessor.split(".");
  return path.reduce((value, key) => {
    if (value === undefined || value === null) {
      return undefined;
    }
    return value[key];
  }, row);
};

export const exportToExcel = ({ fileName, columns, rows, sheetName = "Dados" }) => {
  if (!Array.isArray(columns) || !columns.length) {
    throw new Error("A exportação requer ao menos uma coluna definida.");
  }

  const safeRows = Array.isArray(rows) ? rows : [];
  const headerRow = columns.map((column) => column.header);

  const dataRows = safeRows.map((row) =>
    columns.map((column) => {
      const value = resolveAccessor(row, column.accessor);
      if (value === undefined || value === null) {
        return "";
      }
      return value;
    })
  );

  const worksheet = utils.aoa_to_sheet([headerRow, ...dataRows]);
  const workbook = utils.book_new();
  utils.book_append_sheet(workbook, worksheet, sheetName);

  const today = new Date();
  const dateStamp = today.toISOString().split("T")[0];
  const safeName = fileName.replace(/\s+/g, "_");
  const output = `${safeName}_${dateStamp}.xlsx`;
  writeFile(workbook, output);
};

export default exportToExcel;
