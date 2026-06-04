import React from 'react';
import Icon from '@global/Icon';

export const displayName = 'Interactive Button';
export const shortDescription = 'Premium action button with various styling states';

export default function Button({
  children = 'Action Button',
  variant = 'primary', // 'primary' | 'secondary' | 'outline' | 'ghost'
  iconLeft = '',
  iconRight = '',
  className = '',
}) {
  const baseStyles = 'flex items-center justify-center gap-2 font-medium rounded-lg text-sm transition-all duration-150 select-none py-3 px-5 w-full';
  
  const variants = {
    primary: 'bg-gradient-to-r from-primary to-[#ff6b8b] text-primary-foreground font-bold shadow-md shadow-primary/20',
    secondary: 'bg-muted text-foreground border border-carbon-border',
    outline: 'bg-transparent border border-muted text-foreground',
    ghost: 'bg-transparent text-muted-foreground',
  };

  return (
    <button className={`${baseStyles} ${variants[variant]} ${className}`}>
      {iconLeft && <Icon i={iconLeft} size={16} />}
      <span>{children}</span>
      {iconRight && <Icon i={iconRight} size={16} />}
    </button>
  );
}
