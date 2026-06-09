const { v4: uuidv4 } = require('uuid');
const { pool } = require('../config/database');

// ── POST /api/orders ─────────────────────────────────────────────────────────
// Accepts the full cart and creates a completed order
// Cart item structure:
//   { item_type: 'resource' | 'light_cone', item_id: string, quantity: number }
const createOrder = async (req, res) => {
  const connection = await pool.getConnection();
  try {
    const { cart } = req.body;
    const userId = req.user.id;

    // ── Validation ────────────────────────────────────────────────────────────
    if (!cart || !Array.isArray(cart) || cart.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Cart cannot be empty.',
      });
    }

    await connection.beginTransaction();

    let totalAmount = 0;
    const enrichedItems = [];

    for (const item of cart) {
      const { item_type, item_id, quantity } = item;

      // Validate item_type
      if (!['resource', 'light_cone'].includes(item_type)) {
        await connection.rollback();
        return res.status(400).json({
          success: false,
          message: `Invalid item type: "${item_type}". Must be "resource" or "light_cone".`,
        });
      }

      // Validate quantity
      const qty = parseInt(quantity, 10);
      if (isNaN(qty) || qty < 1) {
        await connection.rollback();
        return res.status(400).json({
          success: false,
          message: 'Each cart item must have a quantity of at least 1.',
        });
      }

      // Fetch item from DB
      let dbItem;
      if (item_type === 'resource') {
        const [rows] = await connection.query(
          'SELECT * FROM resources WHERE id = ? AND is_active = 1',
          [item_id]
        );
        if (rows.length === 0) {
          await connection.rollback();
          return res.status(404).json({
            success: false,
            message: `Resource with id "${item_id}" not found or is unavailable.`,
          });
        }
        dbItem = rows[0];
      } else {
        const [rows] = await connection.query(
          'SELECT * FROM light_cones WHERE id = ? AND is_active = 1',
          [item_id]
        );
        if (rows.length === 0) {
          await connection.rollback();
          return res.status(404).json({
            success: false,
            message: `Light cone with id "${item_id}" not found or is unavailable.`,
          });
        }
        dbItem = rows[0];
      }

      // Check stock
      if (dbItem.stock < qty) {
        await connection.rollback();
        return res.status(400).json({
          success: false,
          message: `Insufficient stock for "${dbItem.name}". Available: ${dbItem.stock}, Requested: ${qty}.`,
        });
      }

      const subtotal = parseFloat(dbItem.price) * qty;
      totalAmount += subtotal;

      enrichedItems.push({
        item_type,
        item_id:    dbItem.id,
        item_name:  dbItem.name,
        quantity:   qty,
        unit_price: parseFloat(dbItem.price),
        subtotal,
      });
    }

    // ── Create the order ──────────────────────────────────────────────────────
    const orderId = uuidv4();

    await connection.query(
      `INSERT INTO orders (id, user_id, total_amount, status)
       VALUES (?, ?, ?, 'completed')`,
      [orderId, userId, totalAmount]
    );

    // ── Insert order items & decrement stock ──────────────────────────────────
    for (const item of enrichedItems) {
      const itemId = uuidv4();

      await connection.query(
        `INSERT INTO order_items
           (id, order_id, item_type, item_id, item_name, quantity, unit_price, subtotal)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          itemId,
          orderId,
          item.item_type,
          item.item_id,
          item.item_name,
          item.quantity,
          item.unit_price,
          item.subtotal,
        ]
      );

      // Decrement stock
      const table = item.item_type === 'resource' ? 'resources' : 'light_cones';
      await connection.query(
        `UPDATE ${table} SET stock = stock - ? WHERE id = ?`,
        [item.quantity, item.item_id]
      );
    }

    await connection.commit();

    // Fetch the full order to return
    const [orderRows] = await pool.query('SELECT * FROM orders WHERE id = ?', [orderId]);
    const [itemRows] = await pool.query('SELECT * FROM order_items WHERE order_id = ?', [orderId]);

    return res.status(201).json({
      success: true,
      message: 'Order placed successfully. Thank you, Trailblazer!',
      data: {
        order: {
          ...orderRows[0],
          items: itemRows,
        },
      },
    });
  } catch (error) {
    await connection.rollback();
    console.error('Create order error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to place order.',
    });
  } finally {
    connection.release();
  }
};

// ── GET /api/orders ──────────────────────────────────────────────────────────
// Get the logged-in user's own orders
const getUserOrders = async (req, res) => {
  try {
    const userId = req.user.id;

    const [orders] = await pool.query(
      'SELECT * FROM orders WHERE user_id = ? ORDER BY created_at DESC',
      [userId]
    );

    // Attach items to each order
    const enrichedOrders = await Promise.all(
      orders.map(async (order) => {
        const [items] = await pool.query(
          'SELECT * FROM order_items WHERE order_id = ?',
          [order.id]
        );
        return { ...order, items };
      })
    );

    return res.status(200).json({
      success: true,
      data: { orders: enrichedOrders },
    });
  } catch (error) {
    console.error('Get user orders error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to retrieve orders.',
    });
  }
};

// ── GET /api/orders/:id ──────────────────────────────────────────────────────
const getOrderById = async (req, res) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;

    const [orders] = await pool.query(
      'SELECT * FROM orders WHERE id = ? AND user_id = ?',
      [id, userId]
    );

    if (orders.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Order not found.',
      });
    }

    const [items] = await pool.query(
      'SELECT * FROM order_items WHERE order_id = ?',
      [id]
    );

    return res.status(200).json({
      success: true,
      data: { order: { ...orders[0], items } },
    });
  } catch (error) {
    console.error('Get order by id error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to retrieve order.',
    });
  }
};

// ── GET /api/orders/admin/all ────────────────────────────────────────────────
// Admin: view all orders across all users
const getAllOrders = async (req, res) => {
  try {
    const [orders] = await pool.query(
      `SELECT o.*, u.username, u.email
       FROM orders o
       JOIN users u ON o.user_id = u.id
       ORDER BY o.created_at DESC`
    );

    const enrichedOrders = await Promise.all(
      orders.map(async (order) => {
        const [items] = await pool.query(
          'SELECT * FROM order_items WHERE order_id = ?',
          [order.id]
        );
        return { ...order, items };
      })
    );

    return res.status(200).json({
      success: true,
      data: { orders: enrichedOrders },
    });
  } catch (error) {
    console.error('Get all orders error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to retrieve orders.',
    });
  }
};

module.exports = { createOrder, getUserOrders, getOrderById, getAllOrders };