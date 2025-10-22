import React from "react";

function EmptyState({ title, description, action }) {
  return (
    <div className="text-center bg-white border border-dashed border-slate-300 rounded-xl py-10 px-6">
      <h3 className="text-lg font-semibold text-slate-700">{title}</h3>
      {description && <p className="text-sm text-slate-500 mt-2">{description}</p>}
      {action && <div className="mt-4 flex justify-center">{action}</div>}
    </div>
  );
}

export default EmptyState;
