import React, { useState } from "react";
import EmptyState from "../common/EmptyState";

function WorkerImportForm({ onImport }) {
  const [rows, setRows] = useState([]);
  const [error, setError] = useState(null);

  const parseFile = async (file) => {
    const text = await file.text();
    const lines = text.split(/\r?\n/).filter(Boolean);
    const [headerLine, ...dataLines] = lines;
    const headers = headerLine.split(",").map((item) => item.trim());
    const expected = [
      "fullName",
      "sectorId",
      "healthUnitId",
      "position",
      "vacationBalance",
      "supervisorId",
    ];
    const missing = expected.filter((field) => !headers.includes(field));
    if (missing.length) {
      throw new Error(`Cabeçalho inválido. Campos em falta: ${missing.join(", ")}`);
    }
    return dataLines.map((line) => {
      const values = line.split(",").map((item) => item.trim());
      const record = {};
      headers.forEach((header, index) => {
        record[header] = values[index];
      });
      record.vacationBalance = Number(record.vacationBalance || 0);
      return record;
    });
  };

  const handleFile = async (event) => {
    const [file] = event.target.files;
    if (!file) return;
    try {
      setError(null);
      const parsed = await parseFile(file);
      setRows(parsed);
    } catch (exception) {
      setRows([]);
      setError(exception.message);
    }
  };

  const handleImport = () => {
    onImport(rows);
  };

  return (
    <div className="space-y-4">
      <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-6">
        <label className="block text-sm font-medium text-slate-700 mb-3">
          Carregar ficheiro CSV com os trabalhadores
        </label>
        <input
          type="file"
          accept=".csv"
          onChange={handleFile}
          className="block w-full text-sm text-slate-500 file:mr-4 file:py-2 file:px-4 file:rounded-md file:border border-slate-200 file:text-sm file:font-semibold file:bg-emerald-50 file:text-emerald-700 hover:file:bg-emerald-100"
        />
        {error && <p className="text-sm text-rose-500 mt-3">{error}</p>}
      </div>
      {!rows.length ? (
        <EmptyState
          title="Nenhum ficheiro processado"
          description="Selecione um ficheiro CSV com as colunas: fullName, sectorId, healthUnitId, position, vacationBalance, supervisorId."
        />
      ) : (
        <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-6">
          <p className="text-sm text-slate-600 mb-3">
            Pré-visualização dos registos ({rows.length})
          </p>
          <div className="max-h-64 overflow-y-auto border border-slate-100 rounded-lg">
            <table className="min-w-full text-sm">
              <thead className="bg-slate-50 text-xs uppercase text-slate-500">
                <tr>
                  <th className="px-3 py-2 text-left">Nome</th>
                  <th className="px-3 py-2 text-left">Sector</th>
                  <th className="px-3 py-2 text-left">Unidade Sanitária (ID)</th>
                  <th className="px-3 py-2 text-left">Posição</th>
                  <th className="px-3 py-2 text-left">Saldo</th>
                  <th className="px-3 py-2 text-left">Supervisor</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {rows.map((row, index) => (
                  <tr key={`${row.fullName}-${index}`}>
                    <td className="px-3 py-2">{row.fullName}</td>
                    <td className="px-3 py-2">{row.sectorId}</td>
                    <td className="px-3 py-2">{row.healthUnitId}</td>
                    <td className="px-3 py-2">{row.position}</td>
                    <td className="px-3 py-2">{row.vacationBalance}</td>
                    <td className="px-3 py-2">{row.supervisorId}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          <button
            type="button"
            onClick={handleImport}
            className="mt-4 inline-flex items-center px-4 py-2 bg-emerald-600 text-white text-sm rounded-lg hover:bg-emerald-700 transition"
          >
            Importar Registos
          </button>
        </div>
      )}
    </div>
  );
}

export default WorkerImportForm;
