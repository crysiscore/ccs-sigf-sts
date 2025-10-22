import React, { useEffect, useState } from "react";
import PageHeader from "../../components/common/PageHeader";
import VacationCalendarBoard from "../../components/vacations/VacationCalendarBoard";
import { vacationService } from "../../services/vacationService";
import { workerService } from "../../services/workerService";

function VacationCalendarPage() {
  const [events, setEvents] = useState([]);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    const load = async () => {
      setLoading(true);
      try {
        const [calendar, workers] = await Promise.all([
          vacationService.calendarView(),
          workerService.list(),
        ]);
        const decorated = calendar.map((event) => {
          const worker = workers.find((item) => item.id === event.workerId);
          return {
            ...event,
            workerName: worker ? worker.fullName : event.workerId,
          };
        });
        setEvents(decorated);
      } finally {
        setLoading(false);
      }
    };
    load();
  }, []);

  return (
    <div className="space-y-6">
      <PageHeader
        title="Plano Anual de Férias"
        description="Visualize pedidos aprovados e pendentes em formato calendário."
      />
      {loading ? (
        <p className="text-sm text-slate-500">A carregar calendário...</p>
      ) : (
        <VacationCalendarBoard events={events} />
      )}
    </div>
  );
}

export default VacationCalendarPage;
