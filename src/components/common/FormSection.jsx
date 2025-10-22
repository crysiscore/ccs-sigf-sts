import React from "react";

function FormSection({ title, description, children }) {
  return (
    <section className="bg-white border border-slate-200 rounded-xl shadow-sm p-6 mb-6">
      <div className="mb-4">
        <h2 className="text-lg font-semibold text-slate-800">{title}</h2>
        {description && <p className="text-sm text-slate-500 mt-1">{description}</p>}
      </div>
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">{children}</div>
    </section>
  );
}

export default FormSection;
