"""Prueba dinámica automatizada del prototipo web local (NO valida servidor ni APK)."""
from playwright.sync_api import sync_playwright
from pathlib import Path
import os
root = Path(__file__).resolve().parents[1]
screens = root/'artifacts'
screens.mkdir(exist_ok=True)
with sync_playwright() as p:
    browser=p.chromium.launch(headless=True, executable_path='/usr/bin/chromium', args=['--no-sandbox'])
    page=browser.new_page(viewport={'width':1280,'height':850}, device_scale_factor=1)
    html=(root/'web/index.html').read_text(encoding='utf-8')
    css=(root/'web/styles.css').read_text(encoding='utf-8')
    model=(root/'web/incident-model.mjs').read_text(encoding='utf-8').replace('export const','const').replace('export function','function')
    app=(root/'web/app.mjs').read_text(encoding='utf-8')
    app='\n'.join(line for line in app.splitlines() if not line.startswith('import '))
    # Prueba el mismo JS del prototipo sin red ni configuración externa.
    page.set_content(html)
    page.add_style_tag(content=css)
    page.evaluate("""() => {let data={};Object.defineProperty(window,'localStorage',{configurable:true,value:{getItem:k=>data[k]??null,setItem:(k,v)=>{data[k]=v}}});}""")
    page.evaluate(model+"\nconst settings={mode:'local',firebase:{}};\n"+app)
    page.get_by_text('Modo local activo').wait_for()
    assert page.locator('#count-total').inner_text() == '0'
    page.locator('#new').click()
    page.locator('[name=tienda]').fill('Sucursal Centro')
    page.locator('[name=area]').fill('Mantenimiento')
    page.locator('[name=categoria]').fill('Equipo')
    page.locator('[name=descripcion]').fill('Luminaria del pasillo central sin funcionamiento.')
    page.locator('[name=responsable]').fill('Responsable A')
    page.locator('[name=prioridad]').select_option('Alta')
    page.locator('#incident-form button[type=submit]').click()
    page.get_by_text('Incidencia registrada correctamente.').wait_for()
    assert page.locator('#count-total').inner_text() == '1'
    page.screenshot(path=str(screens/'01_creacion_consulta.png'), full_page=True)
    page.locator('[data-edit]').click()
    page.locator('[name=estado]').select_option('En atención')
    page.locator('[name=descripcion]').fill('Luminaria dañada; se solicitó reemplazo del equipo.')
    page.locator('#incident-form button[type=submit]').click()
    page.get_by_text('Cambios guardados correctamente.').wait_for()
    assert page.locator('.pill').inner_text() == 'En atención'
    page.screenshot(path=str(screens/'02_actualizacion.png'), full_page=True)
    page.once('dialog', lambda dialog: dialog.accept())
    page.locator('[data-remove]').click()
    page.get_by_text('Incidencia eliminada correctamente.').wait_for()
    assert page.locator('#count-total').inner_text() == '0'
    page.screenshot(path=str(screens/'03_eliminacion.png'), full_page=True)
    print('OK - crear -> consultar -> editar -> eliminar en modo local.')
    browser.close()
