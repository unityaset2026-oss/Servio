type SearchInputProps = {
  value: string;
  onChange: (v: string) => void;
  placeholder?: string;
};

export function SearchInput({
  value,
  onChange,
  placeholder = "Ara...",
}: SearchInputProps) {
  return (
    <div className="relative">
      <svg
        width="16"
        height="16"
        viewBox="0 0 16 16"
        fill="none"
        className="absolute left-4 top-1/2 -translate-y-1/2 text-[var(--color-copy)]"
      >
        <circle cx="7" cy="7" r="5" stroke="currentColor" strokeWidth="1.5" />
        <path
          d="M11 11l3 3"
          stroke="currentColor"
          strokeWidth="1.5"
          strokeLinecap="round"
        />
      </svg>
      <input
        type="text"
        value={value}
        onChange={(e) => onChange(e.target.value)}
        placeholder={placeholder}
        className="w-full rounded-full border border-[var(--color-line)] bg-[var(--color-panel)] py-2.5 pl-11 pr-4 text-sm text-[var(--color-ink)] placeholder:text-[var(--color-copy)] transition focus:border-[var(--color-brand)] focus:outline-none"
      />
    </div>
  );
}
