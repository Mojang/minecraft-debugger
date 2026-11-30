// Copyright (C) Microsoft Corporation.  All rights reserved.

import buttonDisabled from '../../../icons/button_disabled.png';
import buttonEnabled from '../../../icons/button_enabled.png';

export const Icons = {
    enabled: (
        <img src={buttonEnabled} width="25" height="14" alt="Enabled" />
    ),
    disabled: (
        <img src={buttonDisabled} width="25" height="14" alt="Disabled" />
    ),
    restart: (
        <svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path
                d="M8 1V3C5.24 3 3 5.24 3 8C3 10.76 5.24 13 8 13C10.76 13 13 10.76 13 8H15C15 11.87 11.87 15 8 15C4.13 15 1 11.87 1 8C1 4.13 4.13 1 8 1Z"
                fill="currentColor"
            />
            <path d="M8 0L5 3H7V5H9V3H11L8 0Z" fill="currentColor" />
        </svg>
    ),
    pause: (
        <svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path d="M4 2H6V14H4V2ZM10 2H12V14H10V2Z" fill="currentColor" />
        </svg>
    ),
    play: (
        <svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path d="M4 2L12 8L4 14V2Z" fill="currentColor" />
        </svg>
    ),
    slower: (
        <svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path d="M12 2L8 8L12 14V2Z" fill="currentColor" />
            <path d="M8 2L4 8L8 14V2Z" fill="currentColor" />
        </svg>
    ),
    faster: (
        <svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path d="M4 2L8 8L4 14V2Z" fill="currentColor" />
            <path d="M8 2L12 8L8 14V2Z" fill="currentColor" />
        </svg>
    ),
    collapseSidebar: (
        <svg width="20" height="20" viewBox="0 0 16 16" fill="none" stroke="currentColor" xmlns="http://www.w3.org/2000/svg">
            <rect x="1.5" y="2.5" width="13" height="11" rx="2" />
            <path d="M10.5 2.5V13.5M7 5.5L4.75 8L7 10.5" strokeLinecap="round" strokeLinejoin="round" />
        </svg>
    ),
    expandSidebar: (
        <svg width="20" height="20" viewBox="0 0 16 16" fill="none" stroke="currentColor" xmlns="http://www.w3.org/2000/svg">
            <rect x="1.5" y="2.5" width="13" height="11" rx="2" />
            <path d="M10.5 2.5V13.5M5 5.5L7.25 8L5 10.5" strokeLinecap="round" strokeLinejoin="round" />
        </svg>
    ),
};
