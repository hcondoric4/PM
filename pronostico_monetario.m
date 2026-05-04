function [tasa_nominal, reporte] = pronostico_monetario(inflacion_act, pib_real, pib_potencial)
    % PRONOSTICO_MONETARIO Calcula la tasa de interés de referencia 
    % basada en la Regla de Taylor (1993).
    
    %% 1. PARÁMETROS ESTRUCTURALES (Calibración)
    % Estos valores suelen ser estimados por el Banco Central
    meta_inflacion = 3.0;       % Objetivo de inflación (ej. 3%)
    tasa_real_neutral = 2.0;    % Tasa 'r-star' (donde la economía ni se expande ni se contrae)
    
    % Coeficientes de Taylor (Principio de Taylor: phi_inf > 1)
    phi_inf = 1.5;  % Sensibilidad ante la inflación
    phi_y   = 0.5;  % Sensibilidad ante la brecha del producto
    
    %% 2. ANÁLISIS DE BRECHAS (Gap Analysis)
    % La teoría económica dice que el BC reacciona a las desviaciones
    brecha_inflacion = inflacion_act - meta_inflacion;
    
    % Brecha del producto (Output Gap): (Y_t - Y_t*) / Y_t*
    brecha_pib = ((pib_real - pib_potencial) / pib_potencial) * 100;
    
    %% 3. ECUACIÓN DE POLÍTICA (Regla de Taylor)
    % i = r* + pi + 1.5(pi - pi*) + 0.5(y_gap)
    tasa_nominal = tasa_real_neutral + inflacion_act + ...
                   (phi_inf * brecha_inflacion) + ...
                   (phi_y * brecha_pib);
               
    %% 4. SALIDA DETALLADA (Para el Frontend HTML)
    reporte.tasa_nominal = round(tasa_nominal, 2);
    reporte.brecha_pib = round(brecha_pib, 2);
    reporte.brecha_inflacion = round(brecha_inflacion, 2);
    reporte.postura = determinar_postura(tasa_nominal, inflacion_act, tasa_real_neutral);
end

function postura = determinar_postura(i, pi, r_star)
    % Determina si la política es expansiva o contractiva
    tasa_real = i - pi;
    if tasa_real > r_star
        postura = 'Contractiva (Freno)';
    elseif tasa_real < r_star
        postura = 'Expansiva (Estímulo)';
    else
        postura = 'Neutral';
    end
end