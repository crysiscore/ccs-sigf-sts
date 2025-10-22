import React, { useEffect, useState } from "react";
import PageHeader from "../../components/common/PageHeader";
import ReportFilters from "../../components/reports/ReportFilters";
import ReportTemplateCard from "../../components/reports/ReportTemplateCard";
import { sectorService } from "../../services/sectorService";

const templates = [
  {
    id: "annual-summary",
    title: "Resumo Anual",
    description: "Indicadores agregados por sector e estado dos pedidos no ano selecionado.",
  },
  {
    id: "pending-details",
    title: "Detalhes de Pendências",
    description: "Listagem com pedidos pendentes e responsáveis para follow-up.",
  },
  {
    id: "compliance-log",
    title: "Log de Conformidade",
    description: "Histórico de alterações em dados críticos para auditoria.",
  },
];

function ReportsBuilderPage() {
  const [filters, setFilters] = useState({});
  const [selectedTemplate, setSelectedTemplate] = useState(null);
  const [feedback, setFeedback] = useState("");
  const [sectors, setSectors] = useState([]);

  useEffect(() => {
    const load = async () => {
      const records = await sectorService.list();
      setSectors(records);
    };
    load();
  }, []);

  const handleGenerate = () => {
    if (!selectedTemplate) {
      setFeedback("Selecione um modelo de relatório.");
      return;
    }
    setFeedback(`Relatório '${selectedTemplate.title}' preparado com filtros aplicados.`);
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Construtor de Relatórios"
        description="Combine filtros e modelos para gerar relatórios operacionais ou analíticos."
        actions={
          <button
            type="button"
            className="px-4 py-2 rounded-lg bg-emerald-600 text-white text-sm hover:bg-emerald-700"
            onClick={handleGenerate}
          >
            Gerar Relatório
          </button>
        }
      />

      <ReportFilters
        filters={filters}
        onChange={(patch) => setFilters((previous) => ({ ...previous, ...patch }))}
        sectors={sectors}
      />

      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        {templates.map((template) => (
          <ReportTemplateCard
            key={template.id}
            title={template.title}
            description={template.description}
            onSelect={() => setSelectedTemplate(template)}
          />
        ))}
      </div>

      {feedback && (
        <div className="bg-emerald-50 border border-emerald-200 text-emerald-700 text-sm px-4 py-3 rounded-lg">
          {feedback}
        </div>
      )}
    </div>
  );
}

export default ReportsBuilderPage;
