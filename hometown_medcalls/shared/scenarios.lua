HometownScenarios = {
    unconscious = { label = 'Unconscious local', minResponders = 1, model = 'a_m_m_business_01', vitals = { pulse = 54, breathing = 8, spo2 = 88 }, treatments = { 'assess', 'oxygen' }, reward = { 250, 350 } },
    fall = { label = 'Fall with possible fracture', minResponders = 1, model = 'a_f_y_hiker_01', vitals = { pulse = 96, breathing = 20, spo2 = 96 }, treatments = { 'assess', 'splint' }, reward = { 275, 400 } },
    overdose = { label = 'Suspected overdose', minResponders = 2, model = 'a_m_y_skater_01', vitals = { pulse = 48, breathing = 6, spo2 = 82 }, treatments = { 'assess', 'oxygen', 'advanced_airway' }, reward = { 350, 500 } },
    cardiac = { label = 'Cardiac emergency', minResponders = 2, model = 'a_m_o_genstreet_01', vitals = { pulse = 0, breathing = 0, spo2 = 70 }, treatments = { 'cpr', 'aed', 'oxygen' }, reward = { 400, 550 } },
    collision = { label = 'Traffic collision patient', minResponders = 2, model = 'a_f_m_bevhills_01', vitals = { pulse = 110, breathing = 24, spo2 = 91 }, treatments = { 'assess', 'first_aid', 'oxygen', 'transport' }, reward = { 400, 600 } },
    industrial = { label = 'Industrial injury', minResponders = 3, model = 's_m_y_construct_01', vitals = { pulse = 118, breathing = 26, spo2 = 90 }, treatments = { 'assess', 'first_aid', 'splint', 'transport' }, reward = { 450, 650 } },
    smoke = { label = 'Smoke inhalation', minResponders = 3, model = 'a_m_m_hillbilly_01', vitals = { pulse = 120, breathing = 30, spo2 = 78 }, treatments = { 'assess', 'oxygen', 'transport' }, reward = { 425, 625 } }
}

