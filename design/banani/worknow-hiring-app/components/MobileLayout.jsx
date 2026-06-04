import React from 'react';
import Icon from '@global/Icon';

export const displayName = 'Mobile Simulator Layout';
export const shortDescription = 'Enforces a gorgeous mobile screen frame with simulated status and home indicators';

export default function MobileLayout({
  children = null,
  title = '',
  showBackButton = true,
  rightAction = null,
  darkHeader = true,
}) {
  return (
    <div className="flex flex-col min-h-[600px] w-full bg-background text-foreground overflow-hidden">
      {/* iOS Style Status Bar */}
      <div className="flex justify-between items-center px-6 pt-3 pb-2 text-xs text-white/80 select-none bg-background">
        <span className="font-bold tracking-tight">9:41</span>
        <div className="flex items-center gap-1.5">
          <Icon i="signal" size={11} />
          <span className="font-semibold text-[10px]">5G</span>
          <Icon i="battery" size={14} className="text-primary" />
        </div>
      </div>

      {/* Screen Header */}
      {title && (
        <div className="flex items-center justify-between px-4 py-3 border-b border-border bg-background">
          {showBackButton ? (
            <button className="p-1 text-muted-foreground">
              <Icon i="chevron-left" size={20} />
            </button>
          ) : (
            <div className="w-8" />
          )}
          <h2 className="text-base font-bold tracking-wide text-white text-center flex-1">
            {title}
          </h2>
          {rightAction ? (
            <div className="text-sm font-semibold text-primary">{rightAction}</div>
          ) : (
            <div className="w-8" />
          )}
        </div>
      )}

      {/* Screen Content */}
      <div className="flex-1 flex flex-col p-5 bg-gradient-to-b from-background to-carbon-card">
        {children}
      </div>

      {/* Bottom Bar indicator */}
      <div className="py-2 flex justify-center bg-carbon-card select-none">
        <div className="w-32 h-1 bg-muted-foreground/30 rounded-full" />
      </div>
    </div>
  );
}
