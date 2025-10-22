import React, { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import PageHeader from "../../components/common/PageHeader";
import SectorTable from "../../components/sectors/SectorTable";
import { sectorService } from "../../services/sectorService";

function SectorListPage() {
  const navigate = useNavigate();
  const [sectors, setSectors] = useState([]);

  const loadSectors = async () => {
    const records = await sectorService.list();
    setSectors(records);
  };

  useEffect(() => {
    loadSectors();
  }, []);

  const handleDeactivate = async (sector) => {
    await sectorService.deactivate(sector.id);
    loadSectors();
  };

  const actions = (
    <button
      type="button"
      className="px-4 py-2 rounded-lg bg-emerald-600 text-white text-sm hover:bg-emerald-700"
      onClick={() => navigate("/sectors/new")}
    >
      Novo Sector
    </button>
  );

  return (
    <div className="space-y-6">
      <PageHeader
        title="Sectores de Trabalho"
        description="Administre sectores, garantindo unicidade e histórico de alterações."
        actions={actions}
      />
      <SectorTable
        sectors={sectors}
        onEdit={(sector) => navigate(`/sectors/${sector.id}/edit`)}
        onDeactivate={handleDeactivate}
      />
    </div>
  );
}

export default SectorListPage;
