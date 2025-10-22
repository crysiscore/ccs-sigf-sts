import React from "react";

const statusColors = {
  active: "bg-emerald-100 text-emerald-700",
  inactive: "bg-slate-200 text-slate-700",
  pending: "bg-amber-100 text-amber-700",
  approved: "bg-emerald-100 text-emerald-700",
  rejected: "bg-rose-100 text-rose-700",
  cancelled: "bg-slate-200 text-slate-700",
};

function EntityStatusBadge({ status }) {
  const normalized = status ? status.toLowerCase() : "default";
  const className = statusColors[normalized] || "bg-slate-100 text-slate-700";
  return (
    <span
      className={`px-2 py-1 inline-flex text-xs font-medium rounded-full capitalize ${className}`}
    >
      {status || "desconhecido"}
    </span>
  );
}

export default EntityStatusBadge;
