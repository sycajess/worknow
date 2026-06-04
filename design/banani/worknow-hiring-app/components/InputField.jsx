import React from 'react';
import Icon from '@global/Icon';

export const displayName = 'Custom Input Field';
export const shortDescription = 'A static input field styled for modern forms without actual interactive input tags.';

export default function InputField({
  label = 'Label',
  value = '',
  placeholder = 'Enter value...',
  icon = '',
  rightIcon = '',
  className = '',
}) {
  return (
    <div className={`flex flex-col gap-1.5 w-full ${className}`}>
      {label && (
        <label className="text-xs font-semibold text-muted-foreground uppercase tracking-wider">
          {label}
        </label>
      )}
      <div className="flex items-center gap-3 bg-input border border-border rounded-md px-3.5 py-3 text-sm text-foreground">
        {icon && <Icon i={icon} className="text-muted-foreground" size={16} />}
        <div className="flex-1 text-left">
          {value ? (
            <span className="text-foreground">{value}</span>
          ) : (
            <span className="text-muted-foreground">{placeholder}</span>
          )}
        </div>
        {rightIcon && <Icon i={rightIcon} className="text-muted-foreground" size={16} />}
      </div>
    </div>
  );
}
