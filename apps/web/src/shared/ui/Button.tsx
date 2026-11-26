import React from 'react';

interface ButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: 'primary' | 'secondary' | 'danger' | 'ghost' | 'outline';
  size?: 'sm' | 'md' | 'lg';
  glow?: boolean;
}

export function Button({
  variant = 'primary',
  size = 'md',
  glow = false,
  className = '',
  children,
  ...props
}: ButtonProps) {
  const base = 'inline-flex items-center justify-center font-medium rounded-xl transition-all duration-300 disabled:opacity-50 disabled:pointer-events-none';
  const variants = {
    primary: 'bg-brand text-white hover:brightness-110',
    secondary: 'glass text-ink hover:bg-asphalt/80',
    danger: 'bg-danger text-white hover:brightness-110',
    ghost: 'text-muted hover:text-ink hover:bg-asphalt/60',
    outline: 'border border-[var(--border)] text-ink hover:border-brand/50 hover:text-brand hover:bg-brand/5',
  };
  const sizes = {
    sm: 'px-3 py-1.5 text-sm',
    md: 'px-4 py-2.5 text-sm',
    lg: 'px-6 py-3.5 text-base min-h-[48px]',
  };

  return (
    <button
      className={`${base} ${variants[variant]} ${sizes[size]} ${glow && variant === 'primary' ? 'btn-glow' : ''} ${className}`}
      {...props}
    >
      {children}
    </button>
  );
}
