import React from "react";

function ReportTemplateCard({ title, description, onSelect }) {
  return (
    <button
      type="button"
      onClick={onSelect}
      className="w-full text-left bg-white border border-slate-200 rounded-xl shadow-sm p-5 hover:border-emerald-400 focus:outline-none focus:ring-2 focus:ring-emerald-400 transition"
    >
      <h3 className="text-lg font-semibold text-slate-800">{title}</h3>
      <p className="text-sm text-slate-500 mt-2">{description}</p>
    </button>
  );
}

export default ReportTemplateCard;
