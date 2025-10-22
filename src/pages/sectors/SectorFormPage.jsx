import React, { useEffect, useState } from "react";
import { useNavigate, useParams } from "react-router-dom";
import PageHeader from "../../components/common/PageHeader";
import SectorForm from "../../components/sectors/SectorForm";
import { sectorService } from "../../services/sectorService";

function SectorFormPage({ mode = "create" }) {
  const navigate = useNavigate();
  const { sectorId } = useParams();
  const isEditMode = mode === "edit";
  const [form, setForm] = useState({ name: "", unit: "", isActive: true });
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    if (!isEditMode || !sectorId) return;
    const load = async () => {
      setLoading(true);
      try {
        const record = await sectorService.list();
        const sector = record.find((item) => item.id === sectorId);
        if (sector) {
          setForm({ name: sector.name, unit: sector.unit, isActive: sector.isActive });
        }
      } finally {
        setLoading(false);
      }
    };
    load();
  }, [isEditMode, sectorId]);

  const handleSubmit = async (event) => {
    event.preventDefault();
    setLoading(true);
    try {
      if (isEditMode && sectorId) {
        await sectorService.update(sectorId, form);
      } else {
        await sectorService.create(form);
      }
      navigate("/sectors");
    } finally {
      setLoading(false);
    }
  };

  const actions = (
    <button
      type="submit"
      form="sector-form"
      className="px-4 py-2 rounded-lg bg-emerald-600 text-white text-sm hover:bg-emerald-700"
    >
      {isEditMode ? "Guardar Alterações" : "Criar Sector"}
    </button>
  );

  return (
    <div className="space-y-6">
      <PageHeader
        title={isEditMode ? "Editar Sector" : "Novo Sector"}
        description="Defina sectores de trabalho garantindo unicidade de nomes."
        actions={actions}
      />

      {loading && isEditMode ? (
        <p className="text-sm text-slate-500">A carregar sector...</p>
      ) : (
        <form id="sector-form" onSubmit={handleSubmit} className="space-y-6">
          <SectorForm value={form} onChange={setForm} />
        </form>
      )}
    </div>
  );
}

export default SectorFormPage;
