import React, { useEffect, useState } from "react";
import PageHeader from "../../components/common/PageHeader";
import AuditTable from "../../components/audit/AuditTable";
import { auditService } from "../../services/auditService";

function AuditLogPage() {
  const [logs, setLogs] = useState([]);

  useEffect(() => {
    const load = async () => {
      const records = await auditService.list();
      setLogs(records);
    };
    load();
  }, []);

  return (
    <div className="space-y-6">
      <PageHeader
        title="Histórico de Alterações"
        description="Registos de auditoria para alterações em dados críticos."
      />
      <AuditTable logs={logs} />
    </div>
  );
}

export default AuditLogPage;
