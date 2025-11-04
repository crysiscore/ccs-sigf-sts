import React, { useState } from "react";
import { useNavigate } from "react-router-dom";
import PageHeader from "../../components/common/PageHeader";
import WorkerImportForm from "../../components/workers/WorkerImportForm";
import { workerService } from "../../services/workerService";

function WorkerImportPage() {
  const navigate = useNavigate();
  const [feedback, setFeedback] = useState(null);

  const handleImport = async (rows) => {
    try {
      const result = await workerService.importFromSpreadsheet(rows);
      const message = result?.message
        ? result.message
        : `Importação concluída com sucesso, importados ${result?.imported ?? rows.length} trabalhadores.`;
      setFeedback({ type: "success", message });
      setTimeout(() => navigate("/workers"), 1200);
    } catch (error) {
      setFeedback({ type: "error", message: error.message });
    }
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Importar Trabalhadores via Excel"
        description="Carregue um ficheiro CSV/Excel exportado previamente para registar vários trabalhadores de uma só vez."
      />

      {feedback && (
        <div
          className={`px-4 py-3 rounded-lg text-sm ${
            feedback.type === "success"
              ? "bg-blue-50 text-blue-700 border border-blue-200"
              : "bg-rose-50 text-rose-700 border border-rose-200"
          }`}
        >
          {feedback.message}
        </div>
      )}

      <WorkerImportForm onImport={handleImport} />
    </div>
  );
}

export default WorkerImportPage;
