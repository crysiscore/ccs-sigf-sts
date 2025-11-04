import React, { useEffect, useMemo, useState } from "react";
import PageHeader from "../../components/common/PageHeader";
import { workerService } from "../../services/workerService";
import { settingsService } from "../../services/settingsService";
import { exportToExcel } from "../../utils/exportExcel";

function WorkerHighBalancePage() {
  const [workers, setWorkers] = useState([]);
  const [threshold, setThreshold] = useState(15);
  const [loading, setLoading] = useState(false);
  const [search, setSearch] = useState("");
  const [statusFilter, setStatusFilter] = useState("all");
  const [unitFilter, setUnitFilter] = useState("all");
  const [sortField, setSortField] = useState("vacationBalance");
  const [sortDirection, setSortDirection] = useState("desc");

  useEffect(() => {
    const load = async () => {
      setLoading(true);
      try {
        const settings = await settingsService.getSettings();
        const resolvedThreshold = Number(settings?.highBalanceThreshold) || 15;
        setThreshold(resolvedThreshold);
        const highBalanceWorkers = await workerService.listWithHighBalance(resolvedThreshold);
        setWorkers(highBalanceWorkers);
      } finally {
        setLoading(false);
      }
    };
    load();
  }, []);

  const availableUnits = useMemo(() => {
    const set = new Set();
    workers.forEach((worker) => {
      const label = worker.healthUnitName || "Sem unidade";
      set.add(label);
    });
    return Array.from(set).sort();
  }, [workers]);

  const filteredWorkers = useMemo(() => {
    const normalizedSearch = search.trim().toLowerCase();
    const sortMultiplier = sortDirection === "asc" ? 1 : -1;

    return workers
      .filter((worker) => {
        if (statusFilter !== "all" && (worker.status || "").toLowerCase() !== statusFilter) {
          return false;
        }
        if (unitFilter !== "all") {
          const label = worker.healthUnitName || "Sem unidade";
          if (label !== unitFilter) {
            return false;
          }
        }
        if (!normalizedSearch) {
          return true;
        }
        const nameMatch = worker.fullName?.toLowerCase().includes(normalizedSearch);
        const positionMatch = worker.position?.toLowerCase().includes(normalizedSearch);
        return nameMatch || positionMatch;
      })
      .sort((left, right) => {
        if (sortField === "vacationBalance") {
          return (Number(left.vacationBalance || 0) - Number(right.vacationBalance || 0)) * sortMultiplier;
        }
        if (sortField === "fullName") {
          return left.fullName.localeCompare(right.fullName, "pt") * sortMultiplier;
        }
        return 0;
      });
  }, [workers, search, statusFilter, unitFilter, sortField, sortDirection]);

  const toggleSort = (field) => {
    if (sortField === field) {
      setSortDirection((previous) => (previous === "asc" ? "desc" : "asc"));
    } else {
      setSortField(field);
      setSortDirection(field === "vacationBalance" ? "desc" : "asc");
    }
  };

  const handleExport = () => {
    exportToExcel({
      fileName: "Trabalhadores_Saldo_Elevado",
      columns: [
        { header: "Nome", accessor: "fullName" },
        { header: "Função", accessor: "position" },
        { header: "Saldo de Férias (dias)", accessor: (row) => row.vacationBalance ?? 0 },
        { header: "Estado", accessor: "status" },
        { header: "Unidade Sanitária", accessor: (row) => row.healthUnitName || "Sem unidade" },
      ],
      rows: filteredWorkers,
    });
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Saldo de Férias Elevado"
        description="Monitoriza trabalhadores com acumulado de férias acima do limite definido em configuração."
        actions={
          <button
            type="button"
            className="px-4 py-2 rounded-lg border border-blue-200 text-blue-700 text-sm hover:bg-blue-50 disabled:opacity-50 disabled:cursor-not-allowed"
            onClick={handleExport}
            disabled={!workers.length}
          >
            Exportar Excel
          </button>
        }
      />

      <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-5 space-y-4">
        <p className="text-xs text-slate-500">
          Limiar atual definido em configuração: <span className="font-semibold">{threshold} dias</span>
        </p>
        <div className="grid grid-cols-1 md:grid-cols-4 gap-3">
          <div>
            <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
              Pesquisa (nome ou função)
            </label>
            <input
              type="search"
              value={search}
              onChange={(event) => setSearch(event.target.value)}
              className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
              placeholder="Ex.: Ana, Gestor"
              disabled={loading}
            />
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
              Estado
            </label>
            <select
              value={statusFilter}
              onChange={(event) => setStatusFilter(event.target.value)}
              className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
              disabled={loading}
            >
              <option value="all">Todos</option>
              <option value="active">Ativos</option>
              <option value="inactive">Inativos</option>
            </select>
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
              Unidade Sanitária
            </label>
            <select
              value={unitFilter}
              onChange={(event) => setUnitFilter(event.target.value)}
              className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
              disabled={loading}
            >
              <option value="all">Todas</option>
              {availableUnits.map((unit) => (
                <option key={unit} value={unit}>
                  {unit}
                </option>
              ))}
            </select>
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
              Ordenação
            </label>
            <div className="flex gap-2">
              <button
                type="button"
                className={`flex-1 px-3 py-2 rounded-lg border text-sm ${
                  sortField === "vacationBalance"
                    ? "border-blue-400 text-blue-700"
                    : "border-slate-200 text-slate-500"
                }`}
                onClick={() => toggleSort("vacationBalance")}
                disabled={loading}
              >
                Saldo {sortField === "vacationBalance" ? (sortDirection === "asc" ? "↑" : "↓") : ""}
              </button>
              <button
                type="button"
                className={`flex-1 px-3 py-2 rounded-lg border text-sm ${
                  sortField === "fullName"
                    ? "border-blue-400 text-blue-700"
                    : "border-slate-200 text-slate-500"
                }`}
                onClick={() => toggleSort("fullName")}
                disabled={loading}
              >
                Nome {sortField === "fullName" ? (sortDirection === "asc" ? "↑" : "↓") : ""}
              </button>
            </div>
          </div>
        </div>

        {loading ? (
          <p className="text-sm text-slate-500">A carregar dados...</p>
        ) : filteredWorkers.length === 0 ? (
          <p className="text-sm text-slate-500">Nenhum trabalhador corresponde aos critérios.</p>
        ) : (
          <div className="overflow-x-auto">
            <table className="min-w-full divide-y divide-slate-200 text-sm">
              <thead className="bg-slate-50 text-xs uppercase text-slate-500">
                <tr>
                  <th className="px-4 py-3 text-left">Nome</th>
                  <th className="px-4 py-3 text-left">Função</th>
                  <th className="px-4 py-3 text-left">Unidade Sanitária</th>
                  <th className="px-4 py-3 text-left">Saldo</th>
                  <th className="px-4 py-3 text-left">Estado</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {filteredWorkers.map((worker) => (
                  <tr key={worker.id} className="hover:bg-slate-50">
                    <td className="px-4 py-3 font-medium text-slate-800">{worker.fullName}</td>
                    <td className="px-4 py-3 text-slate-600">{worker.position}</td>
                    <td className="px-4 py-3 text-slate-600">{worker.healthUnitName || "Sem unidade"}</td>
                    <td className="px-4 py-3 font-semibold text-blue-700">
                      {Number(worker.vacationBalance || 0)} dias
                    </td>
                    <td className="px-4 py-3 text-slate-600 capitalize">{worker.status || "-"}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}

export default WorkerHighBalancePage;
