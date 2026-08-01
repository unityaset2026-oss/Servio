type PageHeaderProps = {
  title: string;
  description?: string;
  updatedAt?: string;
  actions?: React.ReactNode;
};

export function PageHeader({ title, description, updatedAt, actions }: PageHeaderProps) {
  return (
    <div className="flex flex-col gap-4 md:flex-row md:items-end md:justify-between">
      <div>
        <h1 className="text-2xl font-bold tracking-[-0.48px] text-[var(--color-ink)]">
          {title}
        </h1>
        {description && (
          <p className="mt-1.5 max-w-2xl text-sm leading-5 text-[var(--color-copy)]">
            {description}
          </p>
        )}
        {updatedAt && (
          <p className="mt-2 text-[11px] font-medium text-[var(--color-copy)]">
            Son guncellenme: {updatedAt}
          </p>
        )}
      </div>
      {actions && <div className="flex items-center gap-3">{actions}</div>}
    </div>
  );
}
