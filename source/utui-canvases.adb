--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Ada_2022;

package body uTUI.Canvases is

   use type uTUI.Styles.Boolean_Optional;
   use type uTUI.Styles.Underline_Optional;
   use type uTUI.Styles.Blink_Optional;
   use type uTUI.Styles.Color_Optional;

   procedure Blend
     (Cell  : in out uTUI.Cell_Buffers.Cell;
      Style : uTUI.Styles.Style);

   -----------
   -- Blend --
   -----------

   procedure Blend
     (Cell  : in out uTUI.Cell_Buffers.Cell;
      Style : uTUI.Styles.Style) is
   begin
      if Style.Bold /= uTUI.Styles.Inherited then
         Cell.Style.Bold := Style.Bold;
      end if;

      if Style.Dim /= uTUI.Styles.Inherited then
         Cell.Style.Dim := Style.Dim;
      end if;

      if Style.Italic /= uTUI.Styles.Inherited then
         Cell.Style.Italic := Style.Italic;
      end if;

      if Style.Underline /= uTUI.Styles.Inherited then
         Cell.Style.Underline := Style.Underline;
      end if;

      if Style.Blink /= uTUI.Styles.Inherited then
         Cell.Style.Blink := Style.Blink;
      end if;

      if Style.Inverse /= uTUI.Styles.Inherited then
         Cell.Style.Inverse := Style.Inverse;
      end if;

      if Style.Hidden /= uTUI.Styles.Inherited then
         Cell.Style.Hidden := Style.Hidden;
      end if;

      if Style.Strikethrough /= uTUI.Styles.Inherited then
         Cell.Style.Strikethrough := Style.Strikethrough;
      end if;

      if Style.Foreground /= uTUI.Styles.Inherited then
         Cell.Style.Foreground := Style.Foreground;
      end if;

      if Style.Background /= uTUI.Styles.Inherited then
         Cell.Style.Background := Style.Background;
      end if;

      if Style.Fill in Code_Point then
         Cell.Code := Style.Fill;
      end if;
   end Blend;

   ----------
   -- Fill --
   ----------

   not overriding procedure Fill
     (Self  : in out Canvas;
      Area  : uTUI.Rectangles.Rectangle;
      Style : uTUI.Styles.Style)
   is
      Clipped  : uTUI.Rectangles.Rectangle :=
        uTUI.Rectangles.Intersection
          (Area, uTUI.Cell_Buffers.Get_Bounds (Self.Buffer.all));
      Position : uTUI.Points.Point;
      Cell     : uTUI.Cell_Buffers.Cell;

   begin
      Clipped := uTUI.Rectangles.Intersection (Clipped, Self.Drawing_Area);

      if uTUI.Rectangles.Is_Empty (Clipped) then
         return;
      end if;

      for Row in Clipped.Top .. Clipped.Bottom - 1 loop
         for Column in Clipped.Left .. Clipped.Right - 1 loop
            Position := (Row, Column);
            Cell     := uTUI.Cell_Buffers.Get (Self.Buffer.all, Position);
            Blend (Cell, Style);
            uTUI.Cell_Buffers.Set (Self.Buffer.all, Position, Cell);
         end loop;
      end loop;
   end Fill;

   ---------
   -- Put --
   ---------

   not overriding procedure Put
     (Self      : in out Canvas;
      Character : uTUI.Code_Point)
   is
      use type uTUI.Points.Point;

      Cell : uTUI.Cell_Buffers.Cell;

   begin
      if uTUI.Rectangles.Contains (Self.Drawing_Area, Self.Text_Position) then
         Cell := uTUI.Cell_Buffers.Get (Self.Buffer.all, Self.Text_Position);
         Blend (Cell, Self.Text_Style);
         Cell.Code := Character;
         uTUI.Cell_Buffers.Set (Self.Buffer.all, Self.Text_Position, Cell);
      end if;

      Self.Text_Position := @ + (0, 1);
   end Put;

   ---------
   -- Put --
   ---------

   not overriding procedure Put
     (Self : in out Canvas;
      Text : uTUI.Strings.String_Literal_View) is
   begin
      for C of Text loop
         Put (Self, C);
      end loop;
   end Put;

   ----------------------
   -- Set_Drawing_Area --
   ----------------------

   not overriding procedure Set_Drawing_Area
     (Self : in out Canvas; Area : uTUI.Rectangles.Rectangle) is
   begin
      Self.Drawing_Area := Area;
   end Set_Drawing_Area;

   ----------------
   -- Start_Text --
   ----------------

   not overriding procedure Start_Text
     (Self     : in out Canvas;
      Position : uTUI.Points.Point;
      Style    : uTUI.Styles.Style) is
   begin
      Self.Text_Position := Position;
      Self.Text_Style    := Style;
   end Start_Text;

end uTUI.Canvases;
