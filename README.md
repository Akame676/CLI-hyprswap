# Configuracion para usar el script

**Asi debe estructurarse correctamente tu archivo `hyprpaper.conf`** y dónde deben ubicarse los wallpapers para que **Hyprpaper funcione sin errores**.

---

## 📁 Estructura del archivo `hyprpaper.conf`

Tu archivo `hyprpaper.conf` **DEBE** seguir exactamente este formato:

```ini
wallpaper {
    monitor = DP-1
    path = /home/usuario/Pictures/Wallpapers/rose-pine-sword.jpg
    fit_mode = cover
}

wallpaper {
    monitor = eDP-1
    path = /home/usuario/Pictures/Wallpapers/rose-pine-sword.jpg
    fit_mode = cover
}

splash = false
```
**Recuerda que tus wallpapers deben estar en ~/Pictures/Wallpapers/
Y cuidado con las mayusculas xd**
