import React, { useEffect, useMemo, useState } from "react";
import PageHeader from "../../components/common/PageHeader";
import VacationCalendarBoard from "../../components/vacations/VacationCalendarBoard";
import { vacationService } from "../../services/vacationService";
import { workerService } from "../../services/workerService";
import { locationService } from "../../services/locationService";

function VacationCalendarPage() {
  const [events, setEvents] = useState([]);
  const [loading, setLoading] = useState(false);
  const [filters, setFilters] = useState({
    year: "all",
    month: "all",
    workerId: "all",
    healthUnitId: "all",
    status: "all",
  });
  const [workers, setWorkers] = useState([]);
  const [healthUnits, setHealthUnits] = useState([]);
  const [availableYears, setAvailableYears] = useState([]);

  const monthOptions = useMemo(
    () =>
      [
        { value: "all", label: "Todos os meses" },
        { value: "1", label: "Janeiro" },
        { value: "2", label: "Fevereiro" },
        { value: "3", label: "Março" },
        { value: "4", label: "Abril" },
        { value: "5", label: "Maio" },
        { value: "6", label: "Junho" },
        { value: "7", label: "Julho" },
        { value: "8", label: "Agosto" },
        { value: "9", label: "Setembro" },
        { value: "10", label: "Outubro" },
        { value: "11", label: "Novembro" },
        { value: "12", label: "Dezembro" },
      ],
    []
  );

  const statusOptions = useMemo(
    () => [
      { value: "all", label: "Todos os estados" },
      { value: "pending", label: "Pendente" },
      { value: "approved", label: "Aprovado" },
      { value: "rejected", label: "Rejeitado" },
      { value: "cancelled", label: "Cancelado" },
    ],
    []
  );

  const yearOptions = useMemo(() => {
    if (!availableYears.length) {
      const currentYear = String(new Date().getFullYear());
      return [
        { value: "all", label: "Todos os anos" },
        { value: currentYear, label: currentYear },
      ];
    }
    const records = Array.from(new Set(availableYears)).sort((a, b) => Number(a) - Number(b));
    return [{ value: "all", label: "Todos os anos" }].concat(
      records.map((year) => ({ value: String(year), label: String(year) }))
    );
  }, [availableYears]);

  const handleFilterChange = (patch) => {
    setFilters((previous) => ({ ...previous, ...patch }));
  };

  useEffect(() => {
    const load = async () => {
      setLoading(true);
      try {
        const params = {};
        if (filters.year !== "all") {
          const parsedYear = Number(filters.year);
          if (Number.isFinite(parsedYear)) {
            params.year = parsedYear;
          }
        }
        if (filters.month !== "all") {
          const parsedMonth = Number(filters.month);
          if (Number.isFinite(parsedMonth)) {
            params.month = parsedMonth;
          }
        }
        if (filters.workerId !== "all" && filters.workerId !== "") {
          const parsedWorker = Number(filters.workerId);
          params.workerId = Number.isFinite(parsedWorker) ? parsedWorker : filters.workerId;
        }
        if (filters.healthUnitId !== "all" && filters.healthUnitId !== "") {
          const parsedUnit = Number(filters.healthUnitId);
          params.healthUnitId = Number.isFinite(parsedUnit)
            ? parsedUnit
            : filters.healthUnitId;
        }
        if (filters.status !== "all") params.status = filters.status;

        const [calendar, workerRecords, healthUnitRecords] = await Promise.all([
          vacationService.calendarView(params),
          workers.length ? Promise.resolve(workers) : workerService.list(),
          healthUnits.length
            ? Promise.resolve(healthUnits)
            : locationService.listHealthUnits(),
        ]);

        if (!workers.length) {
          setWorkers(workerRecords);
        }
        if (!healthUnits.length) {
          setHealthUnits(healthUnitRecords);
        }

        const decorated = calendar.map((event) => {
          const worker = (workers.length ? workers : workerRecords).find(
            (item) => item.id === event.workerId
          );
          return {
            ...event,
            workerName: worker ? worker.fullName : event.workerId,
          };
        });

        setAvailableYears((previous) => {
          const current = new Set(previous.map((year) => String(year)));
          decorated.forEach((event) => {
            const baseDate = event?.start ? new Date(event.start) : null;
            if (baseDate instanceof Date && !Number.isNaN(baseDate.getTime())) {
              current.add(String(baseDate.getFullYear()));
            }
          });
          const merged = Array.from(current).sort((a, b) => Number(a) - Number(b));
          if (
            merged.length === previous.length &&
            merged.every((year, index) => String(previous[index]) === year)
          ) {
            return previous;
          }
          return merged;
        });

        setEvents(decorated);
      } finally {
        setLoading(false);
      }
    };
    load();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [filters]);

  return (
    <div className="space-y-6">
      <PageHeader
        title="Plano Anual de Férias"
        description="Visualize pedidos aprovados e pendentes em formato calendário."
      />

      <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-4">
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-5 gap-4">
          <div>
            <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
              Ano
            </label>
            <select
              value={filters.year}
              onChange={(event) => handleFilterChange({ year: event.target.value })}
              className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
            >
              {yearOptions.map((option) => (
                <option key={option.value} value={option.value}>
                  {option.label}
                </option>
              ))}
            </select>
          </div>

          <div>
            <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
              Mês
            </label>
            <select
              value={filters.month}
              onChange={(event) => handleFilterChange({ month: event.target.value })}
              className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
            >
              {monthOptions.map((option) => (
                <option key={option.value} value={option.value}>
                  {option.label}
                </option>
              ))}
            </select>
          </div>

          <div>
            <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
              Colaborador
            </label>
            <select
              value={filters.workerId}
              onChange={(event) => handleFilterChange({ workerId: event.target.value })}
              className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
            >
              <option value="all">Todos</option>
              {workers.map((worker) => (
                <option key={worker.id} value={worker.id}>
                  {worker.fullName}
                </option>
              ))}
            </select>
          </div>

          <div>
            <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
              Unidade Sanitária
            </label>
            <select
              value={filters.healthUnitId}
              onChange={(event) =>
                handleFilterChange({ healthUnitId: event.target.value })
              }
              className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
            >
              <option value="all">Todas</option>
              {healthUnits.map((unit) => (
                <option key={unit.id} value={unit.id}>
                  {unit.name}
                </option>
              ))}
            </select>
          </div>

          <div>
            <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
              Estado
            </label>
            <select
              value={filters.status}
              onChange={(event) => handleFilterChange({ status: event.target.value })}
              className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
            >
              {statusOptions.map((option) => (
                <option key={option.value} value={option.value}>
                  {option.label}
                </option>
              ))}
            </select>
          </div>
        </div>
      </div>

      {loading ? (
        <p className="text-sm text-slate-500">A carregar calendário...</p>
      ) : (
        <VacationCalendarBoard events={events} />
      )}
    </div>
  );
}

export default VacationCalendarPage;
