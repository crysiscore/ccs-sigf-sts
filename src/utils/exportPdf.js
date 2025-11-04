import { jsPDF } from "jspdf";
import autoTable from "jspdf-autotable";

const normalizeRows = (rows, columns) =>
  rows.map((row) =>
    columns.map((column) => {
      if (typeof column.accessor === "function") {
        return column.accessor(row);
      }
      return row[column.accessor];
    })
  );

export const exportToPdf = ({ title = "Exportação", fileName, columns, rows }) => {
  if (!Array.isArray(columns) || !columns.length) {
    throw new Error("Defina as colunas a exportar.");
  }

  const doc = new jsPDF();
  doc.setFontSize(14);
  doc.text(title, 14, 18);

  autoTable(doc, {
    startY: 22,
    head: [columns.map((column) => column.header)],
    body: normalizeRows(rows, columns),
    styles: { fontSize: 9 },
    headStyles: { fillColor: [45, 135, 103] },
  });

  const safeName = fileName || `${title.replace(/\s+/g, "_")}.pdf`;
  doc.save(safeName);
};

export default exportToPdf;
