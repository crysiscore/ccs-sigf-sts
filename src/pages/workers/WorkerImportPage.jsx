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
      await workerService.importFromSpreadsheet(rows);
      setFeedback({ type: "success", message: `Importação concluída (${rows.length} registos).` });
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
              ? "bg-emerald-50 text-emerald-700 border border-emerald-200"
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
