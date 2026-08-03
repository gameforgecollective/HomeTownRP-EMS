-- Merge these entries into ox_inventory/data/items.lua.
return {
    ['ems_trauma_bag'] = {
        label = 'Trauma Bag', weight = 3500, stack = false, close = true,
        description = 'A stocked emergency trauma bag.'
    },
    ['ems_aed'] = {
        label = 'AED', weight = 2500, stack = false, close = true,
        description = 'Automated external defibrillator.'
    },
    ['ems_splint'] = {
        label = 'Splint', weight = 250, stack = true, close = true,
        description = 'A rigid limb splint.'
    },
    ['ems_oxygen'] = {
        label = 'Portable Oxygen', weight = 3000, stack = false, close = true,
        description = 'Portable oxygen cylinder and delivery mask.'
    }
}
