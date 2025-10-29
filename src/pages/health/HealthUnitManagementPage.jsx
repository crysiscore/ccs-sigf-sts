import React, { useEffect, useMemo, useState } from "react";
import { useNavigate, useParams } from "react-router-dom";
import PageHeader from "../../components/common/PageHeader";
import { locationService } from "../../services/locationService";
import { useAuth } from "../../context/AuthContext.jsx";

const SECTIONS = {
  provinces: "Provincias",
  districts: "Distritos",
  units: "Unidades Sanitárias",
};

const isAdminOrRh = (role) => {
  const normalized = (role || "").toUpperCase();
  return normalized === "ADMIN" || normalized === "RH";
};

const initialForms = {
  provinces: { id: null, name: "", isActive: true },
  districts: { id: null, name: "", isActive: true },
  units: { id: null, name: "", provinceId: "", districtId: "", isActive: true },
};

const LIST_FILTER_DEFAULTS = {
  provinces: { query: "", sort: "name-asc", includeInactive: true },
  districts: { query: "", sort: "name-asc", includeInactive: true },
  units: {
    query: "",
    sort: "name-asc",
    includeInactive: true,
    provinceId: "",
    districtId: "",
  },
};

function HealthUnitManagementPage() {
  const navigate = useNavigate();
  const { section } = useParams();
  const { user } = useAuth();
  const allowed = isAdminOrRh(user?.role);
  const activeSection = SECTIONS[section] ? section : "units";
  const [forms, setForms] = useState(initialForms);
  const [loading, setLoading] = useState(false);
  const [feedback, setFeedback] = useState(null);
  const [provinces, setProvinces] = useState([]);
  const [districts, setDistricts] = useState([]);
  const [healthUnits, setHealthUnits] = useState([]);
  const [listFilters, setListFilters] = useState(LIST_FILTER_DEFAULTS);

  useEffect(() => {
    if (!allowed) {
      return;
    }
    const load = async () => {
      setLoading(true);
      try {
        const [provinceRecords, districtRecords, unitRecords] = await Promise.all([
          locationService.listProvinces(),
          locationService.listDistricts(),
          locationService.listHealthUnits({ includeInactive: true }),
        ]);
        setProvinces(provinceRecords);
        setDistricts(districtRecords);
        setHealthUnits(unitRecords);
      } finally {
        setLoading(false);
      }
    };
    load();
  }, [allowed]);

  const handleNav = (target) => {
    navigate(`/health/${target}`);
  };

  const resetForm = (target) => {
    setForms((current) => ({
      ...current,
      [target]: initialForms[target],
    }));
  };

  useEffect(() => {
    resetForm(activeSection);
    setListFilters((current) => ({
      ...current,
      [activeSection]: LIST_FILTER_DEFAULTS[activeSection],
    }));
  }, [activeSection]);

  const handleEdit = (target, record) => {
    setForms((current) => ({
      ...current,
      [target]: {
        ...initialForms[target],
        id: record.id,
        name: record.name,
        isActive: record.isActive,
        provinceId: record.provinceId ? String(record.provinceId) : "",
        districtId: record.districtId ? String(record.districtId) : "",
      },
    }));
  };

  const handleFormChange = (target, patch) => {
    setForms((current) => ({
      ...current,
      [target]: {
        ...current[target],
        ...patch,
      },
    }));
  };

  const showFeedback = (type, message) => {
    setFeedback({ type, message });
    window.scrollTo({ top: 0, behavior: "smooth" });
    setTimeout(() => setFeedback(null), 2500);
  };

  const refreshData = async () => {
    const [provinceRecords, districtRecords, unitRecords] = await Promise.all([
      locationService.listProvinces(),
      locationService.listDistricts(),
      locationService.listHealthUnits({ includeInactive: true }),
    ]);
    setProvinces(provinceRecords);
    setDistricts(districtRecords);
    setHealthUnits(unitRecords);
  };

  const handleFilterChange = (sectionKey, patch) => {
    setListFilters((current) => {
      const nextSection = { ...current[sectionKey], ...patch };
      if (sectionKey === "units" && patch.provinceId !== undefined && patch.provinceId !== current[sectionKey].provinceId) {
        nextSection.districtId = "";
      }
      return {
        ...current,
        [sectionKey]: nextSection,
      };
    });
  };

  const handleSubmit = async (event) => {
    event.preventDefault();
    if (!allowed) {
      return;
    }
    const formData = forms[activeSection];
    const trimmedName = formData.name?.trim();
    if (!trimmedName) {
      showFeedback("error", "O nome é obrigatório.");
      return;
    }
    if (activeSection === "units") {
      if (!formData.provinceId) {
        showFeedback("error", "Selecione a província.");
        return;
      }
      if (!formData.districtId) {
        showFeedback("error", "Selecione o distrito.");
        return;
      }
    }
    setLoading(true);
    try {
      if (activeSection === "provinces") {
        if (formData.id) {
          await locationService.updateProvince(formData.id, {
            name: trimmedName,
            isActive: formData.isActive,
          });
        } else {
          await locationService.createProvince({
            name: trimmedName,
            isActive: formData.isActive,
          });
        }
      }
      if (activeSection === "districts") {
        if (formData.id) {
          await locationService.updateDistrict(formData.id, {
            name: trimmedName,
            isActive: formData.isActive,
          });
        } else {
          await locationService.createDistrict({
            name: trimmedName,
            isActive: formData.isActive,
          });
        }
      }
      if (activeSection === "units") {
        const payload = {
          name: trimmedName,
          provinceId: formData.provinceId,
          districtId: formData.districtId,
          isActive: formData.isActive,
        };
        if (formData.id) {
          await locationService.updateHealthUnit(formData.id, payload);
        } else {
          await locationService.createHealthUnit(payload);
        }
      }
      await refreshData();
      resetForm(activeSection);
      showFeedback("success", "Registo guardado com sucesso.");
    } catch (error) {
      console.error(error);
      showFeedback(
        "error",
        error?.message || "Falha ao guardar o registo. Tente novamente."
      );
    } finally {
      setLoading(false);
    }
  };

  const listData = useMemo(() => {
    const filters = listFilters[activeSection];
    const query = filters.query.trim().toLowerCase();
    const includeInactive = filters.includeInactive;

    const applyCommonFilters = (records) => {
      let subset = Array.isArray(records) ? [...records] : [];
      if (!includeInactive) {
        subset = subset.filter((item) => item.isActive);
      }
      if (query) {
        subset = subset.filter((item) => item.name.toLowerCase().includes(query));
      }
      return subset;
    };

    let dataset = [];
    if (activeSection === "provinces") {
      dataset = applyCommonFilters(provinces);
    } else if (activeSection === "districts") {
      dataset = applyCommonFilters(districts);
    } else {
      dataset = applyCommonFilters(healthUnits)
        .filter((item) =>
          !filters.provinceId || String(item.provinceId) === String(filters.provinceId)
        )
        .filter((item) =>
          !filters.districtId || String(item.districtId) === String(filters.districtId)
        );
    }

    const sortBy = filters.sort;
    const sorted = [...dataset].sort((left, right) => {
      const leftName = (left.name || "").toLowerCase();
      const rightName = (right.name || "").toLowerCase();
      if (sortBy === "name-desc") {
        return rightName.localeCompare(leftName, "pt");
      }
      if (sortBy === "status") {
        if (left.isActive === right.isActive) {
          return leftName.localeCompare(rightName, "pt");
        }
        return left.isActive ? -1 : 1;
      }
      return leftName.localeCompare(rightName, "pt");
    });

    return sorted;
  }, [activeSection, provinces, districts, healthUnits, listFilters]);

  const provinceOptions = useMemo(
    () => provinces.map((province) => ({ value: province.id, label: province.name })),
    [provinces]
  );

  const districtOptions = useMemo(
    () => districts.map((district) => ({ value: district.id, label: district.name })),
    [districts]
  );

  if (!allowed) {
    return (
      <div className="space-y-6">
        <PageHeader
          title="Gestão de Unidades Sanitárias"
          description="Apenas perfis Administrador e Recursos Humanos podem aceder a esta funcionalidade."
        />
        <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-6 text-sm text-slate-600">
          Sem permissões para visualizar esta área.
        </div>
      </div>
    );
  }

  const renderCommonFilters = () => {
    const filters = listFilters[activeSection];
    return (
      <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-4 flex flex-wrap gap-4 items-end">
        <div className="flex-1 min-w-[200px]">
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Pesquisa
          </label>
          <input
            type="text"
            value={filters.query}
            onChange={(event) => handleFilterChange(activeSection, { query: event.target.value })}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
            placeholder="Filtrar por nome"
          />
        </div>
        <div className="min-w-[180px]">
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Ordenação
          </label>
          <select
            value={filters.sort}
            onChange={(event) => handleFilterChange(activeSection, { sort: event.target.value })}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
          >
            <option value="name-asc">Nome (A → Z)</option>
            <option value="name-desc">Nome (Z → A)</option>
            <option value="status">Estado (Ativos primeiro)</option>
          </select>
        </div>
        <div className="flex items-center gap-2 text-sm">
          <input
            id="includeInactive"
            type="checkbox"
            checked={filters.includeInactive}
            onChange={(event) =>
              handleFilterChange(activeSection, { includeInactive: event.target.checked })
            }
            className="w-5 h-5 border-slate-300 rounded text-emerald-600 focus:ring-emerald-500"
          />
          <label htmlFor="includeInactive" className="text-slate-600">
            Mostrar inativos
          </label>
        </div>
        {activeSection === "units" && (
          <>
            <div className="min-w-[180px]">
              <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
                Província
              </label>
              <select
                value={filters.provinceId}
                onChange={(event) =>
                  handleFilterChange("units", { provinceId: event.target.value })
                }
                className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
              >
                <option value="">Todas</option>
                {provinces.map((province) => (
                  <option key={province.id} value={province.id}>
                    {province.name}
                  </option>
                ))}
              </select>
            </div>
            <div className="min-w-[180px]">
              <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
                Distrito
              </label>
              <select
                value={filters.districtId}
                onChange={(event) =>
                  handleFilterChange("units", { districtId: event.target.value })
                }
                className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
              >
                <option value="">Todos</option>
                {districts.map((district) => (
                  <option key={district.id} value={district.id}>
                    {district.name}
                  </option>
                ))}
              </select>
            </div>
          </>
        )}
      </div>
    );
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Gestão de Unidades Sanitárias"
        description="Registe e mantenha as províncias, distritos e unidades sanitárias disponíveis no sistema."
      />

      <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-3 flex flex-wrap gap-3">
        {Object.entries(SECTIONS).map(([key, label]) => (
          <button
            key={key}
            type="button"
            onClick={() => handleNav(key)}
            className={`px-4 py-2 text-sm rounded-lg border transition ${
              activeSection === key
                ? "bg-emerald-600 text-white border-emerald-600"
                : "border-slate-200 text-slate-600 hover:bg-slate-100"
            }`}
          >
            {label}
          </button>
        ))}
      </div>

      {feedback && (
        <div
          className={`px-4 py-3 rounded-lg text-sm ${
            feedback.type === "error"
              ? "bg-rose-50 border border-rose-200 text-rose-700"
              : "bg-emerald-50 border border-emerald-200 text-emerald-700"
          }`}
        >
          {feedback.message}
        </div>
      )}

      <form onSubmit={handleSubmit} className="bg-white border border-slate-200 rounded-xl shadow-sm p-5 space-y-4">
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div>
            <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
              Nome
            </label>
            <input
              type="text"
              value={forms[activeSection].name}
              onChange={(event) =>
                handleFormChange(activeSection, { name: event.target.value })
              }
              className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
              placeholder={`Nome da ${SECTIONS[activeSection].toLowerCase()}`}
              required
            />
          </div>
          {activeSection === "units" && (
            <>
              <div>
                <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
                  Província
                </label>
                <select
                  value={forms.units.provinceId}
                  onChange={(event) =>
                    handleFormChange("units", { provinceId: event.target.value })
                  }
                  className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
                  required
                >
                  <option value="">Selecione</option>
                  {provinceOptions.map((option) => (
                    <option key={option.value} value={option.value}>
                      {option.label}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
                  Distrito
                </label>
                <select
                  value={forms.units.districtId}
                  onChange={(event) =>
                    handleFormChange("units", { districtId: event.target.value })
                  }
                  className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
                  required
                >
                  <option value="">Selecione</option>
                  {districtOptions.map((option) => (
                    <option key={option.value} value={option.value}>
                      {option.label}
                    </option>
                  ))}
                </select>
              </div>
            </>
          )}
          <div>
            <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
              Estado
            </label>
            <select
              value={forms[activeSection].isActive ? "active" : "inactive"}
              onChange={(event) =>
                handleFormChange(activeSection, {
                  isActive: event.target.value === "active",
                })
              }
              className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
            >
              <option value="active">Ativo</option>
              <option value="inactive">Inativo</option>
            </select>
          </div>
        </div>
        <div className="flex items-center gap-3">
          <button
            type="submit"
            className="px-4 py-2 rounded-lg bg-emerald-600 text-white text-sm hover:bg-emerald-700 disabled:opacity-60"
            disabled={loading}
          >
            {forms[activeSection].id ? "Guardar Alterações" : "Adicionar"}
          </button>
          {forms[activeSection].id && (
            <button
              type="button"
              className="px-4 py-2 rounded-lg border border-slate-200 text-sm text-slate-600 hover:bg-slate-100"
              onClick={() => resetForm(activeSection)}
            >
              Cancelar edição
            </button>
          )}
        </div>
      </form>

      {renderCommonFilters()}

      <div className="bg-white border border-slate-200 rounded-xl shadow-sm">
        <div className="overflow-x-auto">
          <table className="min-w-full divide-y divide-slate-200 text-sm">
            <thead className="bg-slate-50 text-xs font-semibold uppercase text-slate-500">
              <tr>
                <th className="px-4 py-3 text-left">Nome</th>
                {activeSection === "units" && (
                  <>
                    <th className="px-4 py-3 text-left">Província</th>
                    <th className="px-4 py-3 text-left">Distrito</th>
                  </>
                )}
                <th className="px-4 py-3 text-left">Estado</th>
                <th className="px-4 py-3 text-right">Ações</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {!listData.length ? (
                <tr>
                  <td colSpan={activeSection === "units" ? 4 : 3} className="px-4 py-4 text-center text-slate-500 text-sm">
                    {loading
                      ? "A carregar registos..."
                      : "Nenhum registo encontrado."}
                  </td>
                </tr>
              ) : (
                listData.map((item) => (
                  <tr key={item.id} className="hover:bg-slate-50">
                    <td className="px-4 py-3 text-slate-800 font-medium">{item.name}</td>
                    {activeSection === "units" && (
                      <>
                        <td className="px-4 py-3 text-slate-600">{item.provinceName || "—"}</td>
                        <td className="px-4 py-3 text-slate-600">{item.districtName || "—"}</td>
                      </>
                    )}
                    <td className="px-4 py-3">
                      <span
                        className={`inline-flex items-center gap-2 px-2.5 py-1 rounded-full text-xs font-semibold ${
                          item.isActive
                            ? "bg-emerald-50 text-emerald-700"
                            : "bg-slate-100 text-slate-500"
                        }`}
                      >
                        <span
                          className={`h-2 w-2 rounded-full ${
                            item.isActive ? "bg-emerald-500" : "bg-slate-400"
                          }`}
                        />
                        {item.isActive ? "Ativo" : "Inativo"}
                      </span>
                    </td>
                    <td className="px-4 py-3 text-right">
                      <div className="inline-flex gap-2">
                        <button
                          type="button"
                          onClick={() => handleEdit(activeSection, item)}
                          className="px-3 py-1.5 text-xs rounded-full border border-emerald-200 bg-emerald-50 text-emerald-700 hover:bg-emerald-100"
                          disabled={loading}
                        >
                          Editar
                        </button>
                        <button
                          type="button"
                          onClick={async () => {
                            setLoading(true);
                            try {
                              if (activeSection === "provinces") {
                                await locationService.updateProvince(item.id, {
                                  isActive: !item.isActive,
                                });
                              } else if (activeSection === "districts") {
                                await locationService.updateDistrict(item.id, {
                                  isActive: !item.isActive,
                                });
                              } else {
                                await locationService.updateHealthUnit(item.id, {
                                  isActive: !item.isActive,
                                });
                              }
                              await refreshData();
                              showFeedback(
                                "success",
                                item.isActive
                                  ? "Registo desativado com sucesso."
                                  : "Registo ativado com sucesso."
                              );
                            } catch (error) {
                              console.error(error);
                              showFeedback(
                                "error",
                                "Não foi possível atualizar o estado."
                              );
                            } finally {
                              setLoading(false);
                            }
                          }}
                          className={`px-3 py-1.5 text-xs rounded-full border ${
                            item.isActive
                              ? "border-rose-200 bg-rose-50 text-rose-600 hover:bg-rose-100"
                              : "border-sky-200 bg-sky-50 text-sky-600 hover:bg-sky-100"
                          }`}
                          disabled={loading}
                        >
                          {item.isActive ? "Desativar" : "Ativar"}
                        </button>
                      </div>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}

export default HealthUnitManagementPage;
