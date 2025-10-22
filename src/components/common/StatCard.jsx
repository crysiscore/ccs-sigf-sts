import React from "react";

function StatCard({ label, value, icon, trend, helper }) {
  return (
    <div className="bg-white rounded-xl shadow-sm border border-slate-200 p-4 flex items-center gap-4">
      {icon && (
        <span className="flex items-center justify-center w-12 h-12 rounded-lg bg-emerald-100 text-emerald-600">
          {icon}
        </span>
      )}
      <div className="flex-1">
        <p className="text-sm text-slate-500">{label}</p>
        <p className="text-2xl font-semibold text-slate-800">{value}</p>
        {(trend || helper) && (
          <div className="flex items-center gap-2 mt-1 text-xs text-slate-500">
            {trend && <span className="font-medium">{trend}</span>}
            {helper && <span>{helper}</span>}
          </div>
        )}
      </div>
    </div>
  );
}

export default StatCard;
