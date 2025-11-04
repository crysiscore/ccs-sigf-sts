import React, { useMemo, useState } from "react";
import { read, utils } from "xlsx";
import EmptyState from "../common/EmptyState";

const REQUIRED_COLUMNS = ["nome", "unidade", "sector", "supervisor", "saldo", "posicao"];

const normalizeKey = (key) =>
  String(key)
    .normalize("NFD")
    .replace(/\p{Diacritic}/gu, "")
    .replace(/\s+/g, "")
    .toLowerCase();

const normalizeRow = (row) => ({
  name: String(row.nome ?? "").trim(),
  unit: String(row.unidade ?? "").trim(),
  sector: String(row.sector ?? "").trim(),
  supervisor: String(row.supervisor ?? "").trim(),
  position: String(row.posicao ?? "").trim(),
  balance: row.saldo,
});

function WorkerImportForm({ onImport }) {
  const [rows, setRows] = useState([]);
  const [error, setError] = useState(null);

  const handleFile = async (event) => {
    const [file] = event.target.files;
    if (!file) return;
    try {
      setError(null);
      const arrayBuffer = await file.arrayBuffer();
      const workbook = read(arrayBuffer, { type: "array" });
      const sheet = workbook.Sheets.worker;
      if (!sheet) {
        throw new Error("Sheet 'worker' não encontrado.");
      }
      const json = utils.sheet_to_json(sheet, { defval: "" });
      if (!json.length) {
        throw new Error("Sheet 'worker' está vazio.");
      }

      const normalizedRows = json.map((row) => {
        const normalized = {};
        Object.entries(row).forEach(([key, value]) => {
          normalized[normalizeKey(key)] = value;
        });
        return normalized;
      });

      const availableColumns = new Set();
      normalizedRows.forEach((row) => {
        Object.keys(row).forEach((key) => availableColumns.add(key));
      });
      const missingColumns = REQUIRED_COLUMNS.filter((column) => !availableColumns.has(column));
      if (missingColumns.length) {
        throw new Error(
          `Cabeçalho inválido. Campos em falta: ${missingColumns
            .map((column) => column.charAt(0).toUpperCase() + column.slice(1))
            .join(", ")}`
        );
      }

      const structured = normalizedRows.map(normalizeRow);
      setRows(structured);
    } catch (exception) {
      setRows([]);
      setError(exception.message);
    }
  };

  const previewRows = useMemo(
    () =>
      rows.map((row) => ({
        ...row,
        balance: row.balance === "" || row.balance === null ? "" : Number(row.balance),
      })),
    [rows]
  );

  const handleImport = () => {
    onImport(
      rows.map((row) => ({
        ...row,
        balance: row.balance === "" || row.balance === null ? "" : Number(row.balance),
      }))
    );
  };

  return (
    <div className="space-y-4">
      <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-6">
        <label className="block text-sm font-medium text-slate-700 mb-3">
          Carregar ficheiro Excel (.xlsx) — sheet "worker"
        </label>
        <input
          type="file"
          accept=".xlsx,.xls"
          onChange={handleFile}
          className="block w-full text-sm text-slate-500 file:mr-4 file:py-2 file:px-4 file:rounded-md file:border border-slate-200 file:text-sm file:font-semibold file:bg-blue-50 file:text-blue-700 hover:file:bg-blue-100"
        />
        <p className="text-xs text-slate-500 mt-2">
          Colunas obrigatórias: Nome, Unidade, Sector, Supervisor, Saldo, Posição.
        </p>
        {error && <p className="text-sm text-rose-500 mt-3">{error}</p>}
      </div>
      {!rows.length ? (
        <EmptyState
          title="Nenhum ficheiro processado"
          description="Selecione um ficheiro Excel com a sheet 'worker' e as colunas Nome, Unidade, Sector, Supervisor, Saldo, Posição."
        />
      ) : (
        <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-6">
          <p className="text-sm text-slate-600 mb-3">
            Pré-visualização dos registos ({previewRows.length})
          </p>
          <div className="max-h-64 overflow-y-auto border border-slate-100 rounded-lg">
            <table className="min-w-full text-sm">
              <thead className="bg-slate-50 text-xs uppercase text-slate-500">
                <tr>
                  <th className="px-3 py-2 text-left">Nome</th>
                  <th className="px-3 py-2 text-left">Unidade</th>
                  <th className="px-3 py-2 text-left">Sector</th>
                  <th className="px-3 py-2 text-left">Supervisor</th>
                  <th className="px-3 py-2 text-left">Saldo</th>
                  <th className="px-3 py-2 text-left">Posição</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {previewRows.map((row, index) => (
                  <tr key={`${row.name}-${index}`}>
                    <td className="px-3 py-2">{row.name}</td>
                    <td className="px-3 py-2">{row.unit}</td>
                    <td className="px-3 py-2">{row.sector}</td>
                    <td className="px-3 py-2">{row.supervisor}</td>
                    <td className="px-3 py-2">{row.balance}</td>
                    <td className="px-3 py-2">{row.position || "—"}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          <button
            type="button"
            onClick={handleImport}
            className="mt-4 inline-flex items-center px-4 py-2 bg-blue-600 text-white text-sm rounded-lg hover:bg-blue-700 transition"
          >
            Importar Registos
          </button>
        </div>
      )}
    </div>
  );
}

export default WorkerImportForm;
