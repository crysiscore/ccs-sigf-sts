import React from "react";

function AuditTable({ logs }) {
  if (!logs.length) {
    return <p className="text-sm text-slate-500">Nenhum evento registado no histórico.</p>;
  }

  return (
    <div className="overflow-x-auto bg-white border border-slate-200 rounded-xl shadow-sm">
      <table className="min-w-full divide-y divide-slate-200">
        <thead className="bg-slate-50 text-xs font-semibold text-slate-500 uppercase tracking-wide">
          <tr>
            <th className="px-4 py-3 text-left">Data</th>
            <th className="px-4 py-3 text-left">Utilizador</th>
            <th className="px-4 py-3 text-left">Entidade</th>
            <th className="px-4 py-3 text-left">Ação</th>
            <th className="px-4 py-3 text-left">Detalhes</th>
          </tr>
        </thead>
        <tbody className="divide-y divide-slate-100 text-sm">
          {logs.map((log) => (
            <tr key={log.id} className="hover:bg-slate-50">
              <td className="px-4 py-3">{log.createdAt}</td>
              <td className="px-4 py-3">{log.actor || "N/A"}</td>
              <td className="px-4 py-3">{log.entityType}</td>
              <td className="px-4 py-3 font-medium text-slate-800">{log.action}</td>
              <td className="px-4 py-3 text-slate-500 text-xs whitespace-pre-wrap">
                {log.description || "-"}
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

export default AuditTable;
