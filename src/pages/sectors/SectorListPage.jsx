import React, { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import PageHeader from "../../components/common/PageHeader";
import SectorTable from "../../components/sectors/SectorTable";
import { sectorService } from "../../services/sectorService";

function SectorListPage() {
  const navigate = useNavigate();
  const [sectors, setSectors] = useState([]);
  const [loading, setLoading] = useState(false);

  const loadSectors = async () => {
    setLoading(true);
    try {
      const records = await sectorService.list();
      setSectors(records);
    } catch (error) {
      console.error("Falha ao carregar sectores.", error);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadSectors();
  }, []);

  const handleToggleStatus = async (sector) => {
    setLoading(true);
    try {
      if (sector.isActive) {
        await sectorService.deactivate(sector.id);
      } else {
        await sectorService.reactivate(sector.id);
      }
      await loadSectors();
    } catch (error) {
      console.error("Falha ao atualizar estado do sector.", error);
    } finally {
      setLoading(false);
    }
  };

  const actions = (
    <button
      type="button"
      className="px-4 py-2 rounded-lg bg-blue-600 text-white text-sm hover:bg-blue-700"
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
        onToggleStatus={handleToggleStatus}
        loading={loading}
      />
    </div>
  );
}

export default SectorListPage;
