$sourceCode = @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public class ImageProcessor {
    public static void MakeBlackTransparent(string inputFile, string outputFile) {
        using (Bitmap img = new Bitmap(inputFile))
        {
            using (Bitmap res = new Bitmap(img.Width, img.Height, PixelFormat.Format32bppArgb))
            {
                Rectangle rect = new Rectangle(0, 0, img.Width, img.Height);
                BitmapData imgData = img.LockBits(rect, ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
                BitmapData resData = res.LockBits(rect, ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
                
                int bytes = Math.Abs(imgData.Stride) * img.Height;
                byte[] rgbValues = new byte[bytes];
                Marshal.Copy(imgData.Scan0, rgbValues, 0, bytes);
                
                byte[] outValues = new byte[bytes];
                for(int i = 0; i < bytes; i += 4) {
                    byte b = rgbValues[i];
                    byte g = rgbValues[i+1];
                    byte r = rgbValues[i+2];
                    
                    int luma = (int)(0.299 * r + 0.587 * g + 0.114 * b);
                    int alpha = 255 - luma;
                    if(alpha < 10) alpha = 0; // clean up edges lightly
                    
                    outValues[i] = 0;   // B
                    outValues[i+1] = 0; // G
                    outValues[i+2] = 0; // R
                    outValues[i+3] = (byte)alpha; // A
                }
                
                Marshal.Copy(outValues, 0, resData.Scan0, bytes);
                img.UnlockBits(imgData);
                res.UnlockBits(resData);
                
                res.Save(outputFile, ImageFormat.Png);
            }
        }
    }
}
"@
Add-Type -TypeDefinition $sourceCode -ReferencedAssemblies System.Drawing
[ImageProcessor]::MakeBlackTransparent("images\logo.png", "images\logo_trans.png")
Remove-Item "images\logo.png" -Force
Rename-Item "images\logo_trans.png" "logo.png"

$files = Get-ChildItem -Filter *.html
foreach ($f in $files) {
    $content = Get-Content $f.FullName -Raw
    $content = $content -replace "mix-blend-mode: multiply;", ""
    $content = $content -replace "mix-blend-mode: screen; filter: invert\(1\);", "filter: invert(1) brightness(100);"
    Set-Content $f.FullName -Value $content
}
